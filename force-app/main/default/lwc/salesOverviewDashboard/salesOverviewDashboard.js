import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import query from '@salesforce/apex/SalesDashboardController.overview';

export default class SalesOverviewDashboard extends LightningElement {
    
    @wire(query) result;

    get error() { return this.result.error; }
    get loading() { return !this.result.data && !this.error; }
    refresh() { return refreshApex(this.result); }

    get metrics() {
        const data = this.result.data;
        if (!data) return [];
        return [
            ['pipeline', 'Open pipeline', 'currency'],
            ['expected', 'Expected revenue', 'currency'],
            ['won', 'Revenue won', 'currency'],
            ['leads', 'All leads'], ['hot', 'Hot prospects'], ['active', 'Open deals'],
            ['conversion', 'Lead conversion', 'percent-fixed'],
            ['win', 'Win rate', 'percent-fixed'],
            ['achievement', 'Current goal', 'percent-fixed']
        ].map(([key, label, format = 'decimal']) => ({
            key, label, format, value: data[key], missing: data[key] == null
        }));
    }
}
