import { LightningElement, wire, api } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import query from '@salesforce/apex/SalesInteractionController.timeline';

export default class CommercialActivityTimeline extends LightningElement {
    @api recordId;
    @wire(query, { recordId: '$recordId' }) result;

    get error() { return this.result.error; }
    get loading() { return !this.result.data && !this.error; }
    refresh() { return refreshApex(this.result); }

    get entries() {
        const { tasks = [], events = [], interactions = [] } = this.result.data || {};
        const rows = [
            ...tasks.map(r => ({ id: r.Id, date: r.ActivityDate, title: r.Subject,
                detail: (r.TaskSubtype || 'Task') + ' · ' + r.Status, open: !r.IsClosed })),
            ...events.map(r => ({ id: r.Id, date: r.StartDateTime, title: r.Subject,
                detail: 'Meeting', open: Date.parse(r.StartDateTime) >= Date.now() })),
            ...interactions.map(r => ({ id: r.Id, date: r.Interaction_Date__c, title: r.Interaction_Type__c,
                detail: [r.Outcome__c, r.Next_Action__c].filter(Boolean).join(' · ') }))
        ];
        return rows.sort((a, b) => Number(!!b.open) - Number(!!a.open)
            || (a.open ? 1 : -1) * ((Date.parse(a.date) || 0) - (Date.parse(b.date) || 0)));
    }
}
