import { createElement } from 'lwc';
import CommercialActivityTimeline from 'c/commercialActivityTimeline';
import query from '@salesforce/apex/SalesInteractionController.timeline';

jest.mock('@salesforce/apex/SalesInteractionController.timeline', () => {
    const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
    return { __esModule: true, default: createApexTestWireAdapter(jest.fn()) };
}, {virtual:true});

function mount() {
    const el = createElement('c-commercial-activity-timeline', { is: CommercialActivityTimeline });
    el.recordId = '006000000000001AAA';
    document.body.appendChild(el);
    return el;
}

const flush = () => new Promise(resolve => setTimeout(resolve, 0));
afterEach(() => {
    while (document.body.firstChild) document.body.removeChild(document.body.firstChild);
    jest.clearAllMocks();
});

it('puts open actions before completed work and includes interactions', async () => {
    const el = mount();
    query.emit({tasks:[{Id:'a',Subject:'Completed call',IsClosed:true,ActivityDate:'2026-05-01'},
        {Id:'b',Subject:'Follow up',IsClosed:false,ActivityDate:'2026-05-02'}],
        interactions:[{Id:'c',Interaction_Type__c:'Demo',Interaction_Date__c:'2026-05-03'}]});
    await flush();
    const entries = el.shadowRoot.querySelectorAll('li');
    expect(entries).toHaveLength(3);
    expect(entries[0].textContent).toContain('Follow up');
    expect(entries[1].textContent).toContain('Demo');
});
