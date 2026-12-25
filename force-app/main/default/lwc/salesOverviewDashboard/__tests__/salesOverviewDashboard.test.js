import { createElement } from 'lwc';
import SalesOverviewDashboard from 'c/salesOverviewDashboard';
import query from '@salesforce/apex/SalesDashboardController.overview';

jest.mock('@salesforce/apex/SalesDashboardController.overview', () => {
    const { createApexTestWireAdapter } = require('@salesforce/sfdx-lwc-jest');
    return { __esModule: true, default: createApexTestWireAdapter(jest.fn()) };
}, {virtual:true});

function mount() {
    const el = createElement('c-sales-overview-dashboard', { is: SalesOverviewDashboard });

    document.body.appendChild(el);
    return el;
}

const flush = () => new Promise(resolve => setTimeout(resolve, 0));
afterEach(() => {
    while (document.body.firstChild) document.body.removeChild(document.body.firstChild);
    jest.clearAllMocks();
});

it('renders zero values and distinguishes undefined rates', async () => {
    const el = mount();
    query.emit({leads: 0, hot: 0, active: 0, pipeline: 0, won: 0, expected: 0,
        conversion: null, win: null, achievement: null});
    await flush();
    const values = el.shadowRoot.querySelectorAll('lightning-formatted-number');
    expect(values).toHaveLength(6);
    expect(values[0].value).toBe(0);
    expect(el.shadowRoot.querySelectorAll('[title="No denominator"]')).toHaveLength(3);
});

it('passes access failures to the alert region', async () => {
    const el = mount();
    query.error({ message: 'No access' });
    await flush();
    const state = el.shadowRoot.querySelector('c-sales-state');
    expect(state.shadowRoot.querySelector('[role="alert"]').textContent).toContain('No access');
});
