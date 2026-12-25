import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, existsSync, readdirSync } from 'node:fs';
import { filterDeals, groupDeals } from '../force-app/main/default/lwc/salesPipelineBoard/deals.js';

const root = 'force-app/main/default/';
const read = name => readFileSync(root + name, 'utf8');
const all = readdirSync(root, { recursive: true }).map(p => p.replaceAll('\\','/'));
const match = (data, pattern) => [...data.matchAll(pattern)].map(m => m[1]);

test('manifest accounts for every metadata file', () => {
    const manifest = readFileSync('manifest/package.xml', 'utf8');
    assert.equal(match(manifest, /<members>([^<]+)/g).length, all.filter(p => p.endsWith('-meta.xml')).length);
});

test('Flow connectors resolve to named nodes and definitions request activation', () => {
    const flows = all.filter(p => p.endsWith('.flow-meta.xml'));
    assert.ok(flows.length >= 7);
    for (const path of flows) {
        const xml = read(path);
        assert.match(xml, /<status>Active<\/status>/);
        const names = match(xml, /<(?:assignments|decisions|recordCreates|recordLookups|recordUpdates|actionCalls|screens)>\s*<name>([^<]+)/g);
        assert.equal(new Set(names).size, names.length);
        const targets = match(xml, /<targetReference>([^<]+)/g);
        for (const name of targets) assert.ok(names.includes(name), path + ' missing ' + name);
        for (const name of names) assert.ok(targets.includes(name), path + ' disconnected ' + name);
    }
});

test('scoring metadata supplies every rule and both thresholds', () => {
    const source = read('classes/LeadScoringService.cls');
    const points = match(source, /result.check\('(\w+)'/g);
    const thresholds = match(source, /threshold\('(\w+)'/g);
    const values = name => match(read('customMetadata/Scoring_Rule.' + name + '.md-meta.xml'),
        /<value [^>]+>(\d+)<\/value>/g).map(Number);
    assert.equal(points.length, 7);
    assert.equal(points.reduce((sum, name) => sum + values(name)[0], 0), 100);
    for (const name of thresholds) assert.ok(values(name)[1] > 0);
    assert.deepEqual([values('Warm')[1], values('Hot')[1]], [40,70]);
});

test('each dashboard widget has a report and custom report type', () => {
    const dashboard = read('dashboards/CRM_Dashboards/Commercial_Performance.dashboard-meta.xml');
    const refs = match(dashboard, /<report>([^<]+)/g);
    assert.equal(refs.length, 8);
    for (const ref of refs) {
        const report = read('reports/' + ref + '.report-meta.xml');
        const [type] = match(report, /<reportType>([^<]+)__c<\/reportType>/g);
        assert.ok(existsSync(root + 'reportTypes/' + type + '.reportType-meta.xml'), ref);
    }
});

test('Lightning bindings have Apex methods and permission set grants', () => {
    const permissions = read('permissionsets/CRM_Sales.permissionset-meta.xml');
    for (const path of all.filter(p => p.startsWith('lwc/') && p.endsWith('.js') && !p.includes('__tests__'))) {
        for (const ref of match(read(path), /@salesforce\/apex\/([\w.]+)/g)) {
            const [name, method] = ref.split('.');
            assert.ok(read('classes/' + name + '.cls').includes(' ' + method + '('), ref);
            assert.ok(permissions.includes('<apexClass>' + name + '<'), ref);
        }
    }
});

test('Sales Path follows OpportunityStage order with probabilities', () => {
    const path = match(read('pathAssistants/CRM_Opportunity.pathAssistant-meta.xml'), /<picklistValueName>([^<]+)/g);
    const stages = read('standardValueSets/OpportunityStage.standardValueSet-meta.xml');
    assert.deepEqual(path, match(stages, /<fullName>([^<]+)/g));
    assert.deepEqual(match(stages, /<probability>(\d+)/g).map(Number), [10,20,40,60,80,100,0]);
});

test('app overrides, custom tabs and Lightning components resolve', () => {
    const app = read('applications/CRM_Intelligent.app-meta.xml');
    for (const name of match(app, /<content>([^<]+)/g)) {
        assert.ok(all.includes('flexipages/' + name + '.flexipage-meta.xml'), name);
    }
    for (const name of match(app, /<tabs>([^<]+)/g).filter(n => !n.startsWith('standard-'))) {
        assert.ok(all.includes('tabs/' + name + '.tab-meta.xml'), name);
    }
    for (const file of all.filter(n => n.endsWith('.flexipage-meta.xml'))) {
        for (const bundle of match(read(file), /<componentName>c:([^<]+)/g)) {
            assert.ok(all.includes('lwc/' + bundle + '/' + bundle + '.js-meta.xml'), bundle);
        }
    }
});

test('permission sets reference existing custom fields and classes', () => {
    for (const file of all.filter(n => n.endsWith('.permissionset-meta.xml'))) {
        const xml = read(file);
        for (const field of match(xml, /<field>([^<]+)/g)) {
            const [obj, name] = field.split('.');
            assert.ok(all.includes('objects/' + obj + '/fields/' + name + '.field-meta.xml'), field);
        }
        for (const name of match(xml, /<apexClass>([^<]+)/g)) {
            assert.ok(all.includes('classes/' + name + '.cls'), name);
        }
    }
});

const rows = [
    { Id: '1', StageName:'Proposal', Name:'Sprint', Account:{Name:'Cobalt Finch'}, Risk_Level__c:'High', OwnerId:'a' },
    { Id: '2', StageName:'Other', Name:'Onboarding', OwnerId:'b' }
];

test('board intersects owner, risk, account and name filters', () => {
    assert.deepEqual(filterDeals(rows, ' cObALt ', true, 'a'), [rows[0]]);
    assert.deepEqual(filterDeals(rows, 'onboard', false, null), [rows[1]]);
    assert.deepEqual(filterDeals(rows, '', true, 'b'), []);
});

test('board preserves empty and unexpected stages without mutating wire data', () => {
    const lanes = groupDeals(rows, [{value:'New',label:'New'}, {value:'Proposal',label:'Proposal'}], '1');
    assert.deepEqual(lanes.map(l => l.cards.length), [0,1,1]);
    assert.ok(lanes[1].cards[0].editing);
    assert.equal(lanes[2].name, 'Other');
    assert.equal(rows[0].editing, undefined);
});
