import { LightningElement, wire, api } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import query from '@salesforce/apex/SalesDashboardController.products';

export default class OpportunityInsights extends LightningElement {
    @api recordId;
    @wire(query, { recordId: '$recordId' }) result;

    get error() { return this.result.error; }
    get loading() { return !this.result.data && !this.error; }
    refresh() { return refreshApex(this.result); }

    fields = ['Amount', 'ExpectedRevenue', 'Probability', 'Risk_Level__c',
        'Discount_Percentage__c', 'CloseDate', 'Last_Stage_Change__c', 'Expected_Margin__c'];
    get products() {
        return (this.result.data || []).map(r => ({id: r.Id, name: r.Product2.Name,
            quantity: r.Quantity, total: r.TotalPrice}));
    }
}
