#!/usr/bin/env ucode
'use strict';
import { cursor } from 'uci';
import { readfile, writefile, rename, unlink, stat, mkdir, chmod } from 'fs';

const path = '/etc/mosdns/dnsmasq-backup.json';
const keys = ['server', 'noresolv', 'rebind_protection', 'cachesize'];
const action = ARGV[0];
function fail(message) { die(`mosdns redirect: ${message}\n`); }
function same(a, b) { return sprintf('%J', a) === sprintf('%J', b); }
function servers(value) { return type(value) == 'array' ? value : value ? [value] : []; }
function current(section) {
	let values = {};
	for (let key in keys) values[key] = section[key] ?? null;
	return values;
}
function fallback(values, target) {
	// Older builds could take a backup while dnsmasq already pointed at MosDNS.
	// If the only default upstream in the backup is the dead self-reference,
	// restore WAN resolvers instead of restoring that loop.
	let list = servers(values.server), safe = filter(list, s => s !== target);
	if (length(safe) != length(list)) {
		values.server = length(safe) ? safe : null;
		if (!length(filter(safe, s => substr(s, 0, 1) !== '/'))) values.noresolv = '0';
	}
	return values;
}

let raw = readfile(path), backup = raw ? json(raw) : null;
if (stat(path) && type(backup) != 'object') fail('invalid or unreadable DNS forwarding backup');
if (!backup && stat('/etc/mosdns/redirect.lock'))
	fail('Legacy redirect.lock has no recoverable DNS server list; review the dnsmasq settings before migration.');
if (action == 'restore' && !backup) exit(0);
if (action == 'check' && !backup && !stat('/tmp/.uci/dhcp')?.size) exit(0);
if (index(['apply', 'restore', 'check'], action) < 0) fail('expected apply, restore, or check');
if (stat('/tmp/.uci/dhcp')?.size) fail('Uncommitted DHCP settings exist; commit or revert them first.');

let u = cursor(), instances = [];
if (!u.load('dhcp')) fail('cannot load DHCP settings');
u.foreach('dhcp', 'dnsmasq', s => { if (s.enabled !== '0' && s.port !== '0') push(instances, s); });
let section = instances[0];
if (backup) {
	if (!backup.section || type(backup.values) != 'object') fail('invalid backup');
	let matches = filter(instances, s => s['.name'] === backup.section &&
		(!backup.identity || same(backup.identity, [s.domain ?? null, s.interface ?? null, s.port ?? null, s['.anonymous'] ? length(instances) : null])));
	if (length(matches) != 1) fail('original dnsmasq instance cannot be identified; backup retained');
	section = matches[0];
	if (backup.applied && !same(current(section), backup.applied) && !same(current(section), backup.values))
		fail('dnsmasq settings changed during takeover; backup retained');
}
if (!section) fail('no enabled DNS instance');
if (action == 'check') exit(0);
let sid = section['.name'];
function put(key, value) {
	if (value == null) u.delete('dhcp', sid, key);
	else if (!u.set('dhcp', sid, key, value)) fail(`cannot stage ${key}`);
}
function commit(values) {
	if (stat('/tmp/.uci/dhcp')?.size) fail('DHCP settings changed concurrently; backup retained');
	let before = current(section);
	for (let key in keys) if (!same(before[key], values[key])) put(key, values[key]);
	if (!u.commit('dhcp')) fail('cannot commit DHCP changes; backup retained');
}
if (action == 'restore') {
	let target = servers(backup.applied?.server || section.server)[0];
	let values = backup.applied ? backup.values : (match(target || '', /^127\.0\.0\.1#[0-9]+$/) ? fallback(backup.values, target) : backup.values);
	commit(values);
	if (ARGV[1] !== 'keep' && !unlink(path)) fail('restored, but could not remove backup');
	exit(0);
}

let port = ARGV[1];
if (!match(port || '', /^[0-9]+$/) || +port < 1 || +port > 65535) fail('invalid DNS port');
let target = `127.0.0.1#${port}`;
if (!backup) backup = { section: sid, values: fallback(current(section), target) };
else if (!backup.applied) backup.values = fallback(backup.values, target);
let applied = { ...backup.values, server: [target, ...filter(servers(backup.values.server), s => substr(s, 0, 1) === '/')], noresolv: '1' };
backup.identity = [section.domain ?? null, section.interface ?? null, section.port ?? null, section['.anonymous'] ? length(instances) : null];
backup.applied = applied;
mkdir('/etc/mosdns', 0755);
let tmp = path + '.tmp', text = sprintf('%J\n', backup);
if (writefile(tmp, text) != length(text) || !chmod(tmp, 0600) || !rename(tmp, path)) fail('could not persist backup; DHCP unchanged');
commit(applied);
