import { createElement } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import explain from '@salesforce/apex/LeadScoringService.explain';
import Panel from 'c/leadQualificationPanel';

jest.mock('@salesforce/apex/LeadScoringService.explain', () => {
    const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
    return { __esModule: true, default: createApexTestWireAdapter(jest.fn()) };
}, {virtual:true});

afterEach(() => {
    while (document.body.firstChild) document.body.removeChild(document.body.firstChild);
});

it('shows the server explanation and passes the lead to guided qualification', async () => {
    const el = createElement('c-lead-qualification-panel', {is:Panel});
    el.recordId = '00Q000000000001AAA';
    document.body.appendChild(el);
    const fields = Object.fromEntries(Object.entries({
        Name:'Alex', Company:'Example', Qualified__c:false, IsConverted:false,
        Status:'Working', Next_Follow_Up__c:null, LastModifiedDate:'2026-06-01'
    }).map(([field,value]) => [field,{value}]));
    getRecord.emit({id: el.recordId,fields});
    explain.emit({score:80,level:'Hot',criteria:['+10 / 10 · Company supplied']});
    await Promise.resolve();
    expect(el.shadowRoot.textContent).toContain('Hot');
    expect(el.shadowRoot.textContent).toContain('Company supplied');
    el.shadowRoot.querySelector('lightning-button').click();
    await Promise.resolve();
    expect(el.shadowRoot.querySelector('lightning-flow').flowInputVariables[0].value).toBe(el.recordId);
});
