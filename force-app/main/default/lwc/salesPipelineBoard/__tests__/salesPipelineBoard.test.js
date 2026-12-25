import {createElement} from 'lwc';
import {getObjectInfo,getPicklistValues} from 'lightning/uiObjectInfoApi';
import pipeline from '@salesforce/apex/SalesDashboardController.pipeline';
import Board from 'c/salesPipelineBoard';

jest.mock('@salesforce/apex/SalesDashboardController.pipeline', () => ({__esModule:true, default:jest.fn()}), {virtual:true});

afterEach(() => {
    while (document.body.firstChild) document.body.removeChild(document.body.firstChild);
    jest.clearAllMocks();
});

it('renders stages in metadata order and edits the chosen record', async () => {
    pipeline.mockResolvedValue([{Id:'a',Name:'Review',StageName:'Proposal',Risk_Level__c:'High'}]);
    const el = createElement('c-sales-pipeline-board', {is:Board});
    document.body.appendChild(el);
    getObjectInfo.emit({defaultRecordTypeId:'012000000000000AAA'});
    await Promise.resolve();
    getPicklistValues.emit({values:[{value:'Prospecting',label:'Prospecting'}, {value:'Proposal',label:'Proposal'}]});
    await new Promise(resolve => setTimeout(resolve,0));
    expect(el.shadowRoot.querySelectorAll('section')).toHaveLength(2);
    expect(el.shadowRoot.querySelector('article').textContent).toContain('High risk');
    el.shadowRoot.querySelector('article lightning-button').click();
    await Promise.resolve();
    expect(el.shadowRoot.querySelector('lightning-record-edit-form').recordId).toBe('a');
    const search = el.shadowRoot.querySelector('lightning-input');
    search.value = 'another company';
    search.dispatchEvent(new CustomEvent('change'));
    await Promise.resolve();
    expect(el.shadowRoot.querySelector('article')).toBeNull();
});
