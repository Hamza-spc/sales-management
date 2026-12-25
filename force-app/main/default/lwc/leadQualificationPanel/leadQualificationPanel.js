import { LightningElement, api, wire } from 'lwc';
import { getRecord, notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import { NavigationMixin } from 'lightning/navigation';
import { encodeDefaultFieldValues } from 'lightning/pageReferenceUtils';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import explain from '@salesforce/apex/LeadScoringService.explain';

const FIELDS = ['Lead.Company','Lead.Name','Lead.Status','Lead.Qualified__c','Lead.Next_Follow_Up__c',
    'Lead.Lead_Score__c','Lead.IsConverted','Lead.LastModifiedDate'];

export default class LeadQualificationPanel extends NavigationMixin(LightningElement) {
    @api recordId;
    guiding = false;
    lead = {};
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    receiveLead(result) {
        const previous = this.lead.data;
        this.lead = result;
        if (previous && previous.id === result.data?.id
            && previous.fields.LastModifiedDate.value !== result.data.fields.LastModifiedDate.value) {
            this.refresh();
        }
    }
    @wire(explain, { recordId: '$recordId' }) evaluation;

    get error() { return this.lead.error || this.evaluation.error; }
    get loading() { return !this.lead.data || !this.evaluation.data; }
    get info() {
        const f = this.lead.data?.fields;
        const r = this.evaluation.data;
        if (!f || !r) return {};
        const qualified = f.Qualified__c.value;
        const converted = f.IsConverted.value;
        let advice = 'Complete discovery and agree on a follow-up date.';
        if (r.level === 'Hot') advice = 'Call within one day and confirm buying authority.';
        if (qualified) advice = 'Review existing matches, then choose Convert.';
        if (converted) advice = 'Continue on the converted account.';
        return { ...r, qualified, converted, advice, company: f.Company.value,
            name: f.Name.value, status: f.Status.value, next: f.Next_Follow_Up__c.value };
    }

    get inputs() { return [{ name: 'recordId', type: 'String', value: this.recordId }]; }
    guide() { this.guiding = true; }
    cancel() { this.guiding = false; }
    async statusChange(event) {
        if (event.detail.status === 'FINISHED' || event.detail.status === 'FINISHED_SCREEN') {
            this.cancel();
            await notifyRecordUpdateAvailable([{ recordId: this.recordId }]);
            await this.refresh();
        }
        if (event.detail.status === 'ERROR') {
            this.dispatchEvent(new ShowToastEvent({ title: 'Qualification failed', variant: 'error',
                message: 'Check Flow access and retry.' }));
        }
    }
    refresh() { return refreshApex(this.evaluation); }
    followUp() {
        const fields = { WhoId: this.recordId, Subject: 'Call prospect' };
        if (this.info.next) fields.ActivityDate = this.info.next;
        this[NavigationMixin.Navigate]({ type: 'standard__objectPage',
            attributes: { objectApiName: 'Task', actionName: 'new' },
            state: { defaultFieldValues: encodeDefaultFieldValues(fields) } });
    }
}
