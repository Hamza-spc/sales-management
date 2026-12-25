import { spawnSync } from 'node:child_process';

const action = process.argv[2];
const alias = 'sales-crm';
if (!['deploy', 'validate', 'seed', 'verify', 'test', 'open'].includes(action)) {
    throw new Error('Use deploy, validate, seed, verify, test or open.');
}

// The Windows CLI ships as sf.cmd. All arguments below are fixed by this script.
function sf(args, capture = false) {
    const windows = process.platform === 'win32';
    const command = [...args, '--target-org', alias];
    const result = windows
        ? spawnSync('cmd.exe', ['/d', '/s', '/c', 'sf.cmd ' + command.map(arg => '"' + arg + '"').join(' ')],
            { stdio: capture ? 'pipe' : 'inherit', encoding: 'utf8', windowsVerbatimArguments: true })
        : spawnSync('sf', command, { stdio: capture ? 'pipe' : 'inherit', encoding: 'utf8' });
    if (result.status !== 0) {
        if (capture) console.error('Cannot verify sales-crm. Check Salesforce CLI, authentication and org access.');
        process.exit(result.status || 1);
    }
    return capture ? JSON.parse(result.stdout).result : undefined;
}

const org = sf(['data', 'query', '--query', 'SELECT OrganizationType FROM Organization LIMIT 1', '--json'], true);
if (org.records?.[0]?.OrganizationType !== 'Developer Edition') {
    throw new Error('Refusing to operate outside a Developer Edition lab.');
}
if (['deploy','validate'].includes(action)) {
    sf(['project','deploy','start','--source-dir','force-app','--wait','60',
        '--test-level','RunLocalTests', ...(action === 'validate' ? ['--dry-run'] : [])]);
}
if (action === 'deploy') {
    for (const name of ['CRM_Sales','CRM_Manager','CRM_Admin']) sf(['org','assign','permset','--name',name]);
    sf(['apex','run','--file','scripts/schedule.apex']);
}
if (action === 'seed') sf(['apex','run','--file','data/seed.apex']);
if (action === 'verify') sf(['apex','run','--file','scripts/verify.apex']);
if (action === 'test') sf(['apex','run','test','--test-level','RunLocalTests','--code-coverage','--result-format','human','--wait','30']);
if (action === 'open') sf(['org','open']);
