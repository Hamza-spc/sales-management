import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import STAGE from '@salesforce/schema/Opportunity.StageName';
import USER from '@salesforce/user/Id';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import pipeline from '@salesforce/apex/SalesDashboardController.pipeline';

export default class SalesPipelineBoard extends NavigationMixin(LightningElement) {
    @wire(getObjectInfo, { objectApiName: 'Opportunity' }) objectInfo;
    @wire(getPicklistValues, { recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName: STAGE }) stages;
    rows = [];
    search = '';
    mine = false;
    high = false;
    editing;
    failure;
    busy = false;
    more = false;

    connectedCallback() { this.refresh(); }
    refresh() { return this.load(false); }
    next() { return this.load(true); }
    async load(append) {
        if (this.busy) return;
        this.busy = true;
        this.failure = undefined;
        try {
            const afterId = append ? this.rows[this.rows.length - 1].Id : null;
            const page = await pipeline({ afterId });
            this.rows = append ? [...this.rows, ...page] : page;
            this.more = page.length === 200;
        } catch (error) {
            this.failure = error;
        } finally {
            this.busy = false;
        }
    }
    get error() { return this.failure || this.stages.error || this.objectInfo.error; }
    get loading() { return this.busy || !this.stages.data; }
    get filtered() {
        return this.rows.filter(r => (!this.mine || r.OwnerId === USER)
            && (!this.high || r.Risk_Level__c === 'High')
            && [r.Name, r.Account?.Name].join(' ').toLowerCase().includes(this.search));
    }
    get lanes() {
        const groups = new Map((this.stages.data?.values || []).map(s =>
            [s.value, { name: s.label, key: s.value, cards: [] }]));
        for (const row of this.filtered) {
            if (!groups.has(row.StageName)) {
                groups.set(row.StageName, { name: row.StageName, key: row.StageName, cards: [] });
            }
            groups.get(row.StageName).cards.push({ ...row, account: row.Account?.Name,
                editing: row.Id === this.editing, editLabel: 'Change stage for ' + row.Name,
                badge: row.Risk_Level__c === 'High' ? 'slds-badge slds-theme_error' : 'slds-badge' });
        }
        return [...groups.values()];
    }
    searchChanged(event) { this.search = event.target.value.trim().toLowerCase(); }
    ownerChanged(event) { this.mine = event.target.checked; }
    riskChanged(event) { this.high = event.target.checked; }
    open(event) {
        this[NavigationMixin.Navigate]({ type: 'standard__recordPage',
            attributes: { recordId: event.currentTarget.dataset.id, objectApiName: 'Opportunity', actionName: 'view' } });
    }
    edit(event) { this.editing = event.currentTarget.dataset.id; }
    cancel() { this.editing = undefined; }
    async saved() {
        this.cancel();
        this.dispatchEvent(new ShowToastEvent({ title: 'Opportunity updated', variant: 'success',
            message: 'The pipeline is refreshing.' }));
        const count = this.rows.length;
        await this.refresh();
        for (let i = 200; i < count && this.more && !this.failure; i += 200) await this.next();
    }
}
