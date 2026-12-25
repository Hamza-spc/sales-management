import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import query from '@salesforce/apex/SalesTargetService.current';

export default class SalesTargetTracker extends LightningElement {
    
    @wire(query) result;

    get error() { return this.result.error; }
    get loading() { return !this.result.data && !this.error; }
    refresh() { return refreshApex(this.result); }

    get rows() {
        return (this.result.data || []).map(row => {
            const actual = row.Won_Revenue__c;
            const goal = row.Target_Amount__c;
            const percent = Math.round(1000 * actual / goal) / 10;
            return { id: row.Id, rep: row.Sales_Representative__r.Name, actual, goal,
                start: row.Period_Start__c, end: row.Period_End__c, percent,
                progress: Math.min(100, percent), remaining: Math.max(0, goal - actual) };
        });
    }
}
