import { createElement } from 'lwc';
import SalesTargetTracker from 'c/salesTargetTracker';
import query from '@salesforce/apex/SalesTargetService.current';

jest.mock('@salesforce/apex/SalesTargetService.current', () => {
    const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
    return { __esModule: true, default: createApexTestWireAdapter(jest.fn()) };
}, {virtual:true});

function mount() {
    const el = createElement('c-sales-target-tracker', { is: SalesTargetTracker });

    document.body.appendChild(el);
    return el;
}

const flush = () => new Promise(resolve => setTimeout(resolve, 0));
afterEach(() => {
    while (document.body.firstChild) document.body.removeChild(document.body.firstChild);
    jest.clearAllMocks();
});

it('caps progress and preserves actual overachievement', async () => {
    const el = mount();
    query.emit([{Id:'target', Sales_Representative__r:{Name:'Morgan'}, Won_Revenue__c:120, Target_Amount__c:100}]);
    await flush();
    expect(el.shadowRoot.querySelector('lightning-progress-bar').value).toBe(100);
    expect(el.shadowRoot.textContent).toContain('120%');
    const amounts = el.shadowRoot.querySelectorAll('lightning-formatted-number');
    expect(amounts[2].value).toBe(0);
});

it('explains an empty period', async () => {
    const el = mount();
    query.emit([]);
    await flush();
    expect(el.shadowRoot.textContent).toContain('No active target');
});
