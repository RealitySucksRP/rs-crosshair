'use strict';

const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');

const root = path.resolve(__dirname, '..');
const read = (relative) => fs.readFileSync(path.join(root, relative), 'utf8');

test('managed-host persistence prefers optional SQL without making oxmysql a hard dependency', () => {
    const server = read('server.lua');
    const manifest = read('fxmanifest.lua');

    assert.match(server, /exports\.oxmysql:isReady\(\)/);
    assert.match(server, /CREATE TABLE IF NOT EXISTS `%s`/);
    assert.match(server, /persistence=sql/);
    assert.doesNotMatch(manifest, /@oxmysql\/lib\/MySQL\.lua/);
    assert.doesNotMatch(manifest, /['\"]oxmysql['\"]/);
});

test('read-only JSON failure becomes a no-spam fallback instead of retrying the same write forever', () => {
    const server = read('server.lua');

    assert.match(server, /jsonWritable = false/);
    assert.match(server, /backend = 'memory'/);
    assert.match(server, /Memory is a deliberate no-spam fallback/);
    assert.doesNotMatch(server, /crosshair changes remain queued for retry/);
});

test('legacy JSON settings are still loaded and queued for automatic SQL migration', () => {
    const server = read('server.lua');

    assert.match(server, /LoadResourceFile\(GetCurrentResourceName\(\), saveFile\)/);
    assert.match(server, /Existing JSON-only players are migrated automatically/);
    assert.match(server, /ON DUPLICATE KEY UPDATE/);
});


test('player identifier helper is defined exactly once before all handler calls', () => {
    const server = read('server.lua');
    const definition = server.indexOf('local function GetPlayerKey(src)');
    assert.ok(definition >= 0, 'GetPlayerKey definition is missing');
    const calls = [...server.matchAll(/GetPlayerKey\(src\)/g)].map(match => match.index);
    assert.ok(calls.length >= 2, 'expected event handlers to use GetPlayerKey');
    assert.equal((server.match(/local function GetPlayerKey\(src\)/g) || []).length, 1);
    assert.ok(calls.filter(index => index !== definition + 'local function '.length).every(index => index > definition),
        'GetPlayerKey must be defined before handler calls');
});
