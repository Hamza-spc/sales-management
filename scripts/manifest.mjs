import {readFileSync, readdirSync, writeFileSync, mkdirSync} from 'node:fs';

const root = 'force-app/main/default/';
const members = new Map();
for (const path of readdirSync(root, {recursive:true}).sort()) {
    if (!path.endsWith('-meta.xml')) continue;
    const source = readFileSync(root + path, 'utf8');
    const type = source.match(/<(\w+) xmlns=/)[1];
    const parts = path.replaceAll('\\','/').split('/');
    let name = parts.at(-1).replace(/\.\w+-meta.xml$/, '');
    if (parts[0] === 'objects' && parts.length === 4) name = parts[1] + '.' + name;
    if (['Dashboard', 'Report'].includes(type)) name = parts[1] + '/' + name;
    if (!members.has(type)) members.set(type, []);
    members.get(type).push(name);
}
const blocks = [...members.keys()].sort().map(type => [
    '    <types>',
    ...members.get(type).sort().map(n => '        <members>' + n + '</members>'),
    '        <name>' + type + '</name>',
    '    </types>'
].join('\n'));
mkdirSync('manifest', {recursive:true});
writeFileSync('manifest/package.xml', [
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<Package xmlns="http://soap.sforce.com/2006/04/metadata">',
    ...blocks,
    '    <version>63.0</version>',
    '</Package>', ''
].join('\n'));
