import { LightningElement, api } from 'lwc';

export default class SalesState extends LightningElement {
    @api loading = false;
    @api error;

    get message() {
        const body = this.error?.body;
        return (Array.isArray(body) ? body[0]?.message : body?.message)
            || this.error?.message || 'Unable to load data. Check your access and refresh.';
    }
}
