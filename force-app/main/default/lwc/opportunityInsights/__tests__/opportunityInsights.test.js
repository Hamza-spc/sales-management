import { createElement } from 'lwc';
import OpportunityInsights from 'c/opportunityInsights';
import query from '@salesforce/apex/SalesDashboardController.products';

jest.mock('@salesforce/apex/SalesDashboardController.products', () => {
    const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
    return { __esModule: true, default: createApexTestWireAdapter(jest.fn()) };
}, {virtual:true});

function mount() {
    const el = createElement('c-opportunity-insights', { is: OpportunityInsights });
    el.recordId = '006000000000001AAA';
    document.body.appendChild(el);
    return el;
}

const flush = () => new Promise(resolve => setTimeout(resolve, 0));
afterEach(() => {
    while (document.body.firstChild) document.body.removeChild(document.body.firstChild);
    jest.clearAllMocks();
});

it('renders product name, quantity and price', async () => {
    const el = mount();
    query.emit([{Id:'line',Product2:{Name:'Audit'},Quantity:3,TotalPrice:150}]);
    await flush();
    expect(el.shadowRoot.textContent).toContain('Audit');
    expect(el.shadowRoot.querySelector('lightning-formatted-number').value).toBe(150);
});
