export function filterDeals(rows, search, high, owner) {
    const query = search.trim().toLowerCase();
    return rows.filter(row => (!owner || row.OwnerId === owner)
        && (!high || row.Risk_Level__c === 'High')
        && [row.Name, row.Account?.Name].join(' ').toLowerCase().includes(query));
}

export function groupDeals(rows, stages, editing) {
    const groups = new Map(stages.map(s => [s.value, { name: s.label, key: s.value, cards: [] }]));
    for (const row of rows) {
        if (!groups.has(row.StageName)) {
            groups.set(row.StageName, { name: row.StageName, key: row.StageName, cards: [] });
        }
        groups.get(row.StageName).cards.push({ ...row, account: row.Account?.Name,
            editing: row.Id === editing, editLabel: 'Change stage for ' + row.Name,
            badge: row.Risk_Level__c === 'High' ? 'slds-badge slds-theme_error' : 'slds-badge' });
    }
    return [...groups.values()];
}
