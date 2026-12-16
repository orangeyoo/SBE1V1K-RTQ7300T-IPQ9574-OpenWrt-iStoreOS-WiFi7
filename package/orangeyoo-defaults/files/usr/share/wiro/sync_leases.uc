#!/usr/bin/ucode
'use strict';

import { readfile, writefile, popen, access } from 'fs';
import { cursor } from 'uci';

function trim(s) {
	return s ? replace(s, /^\s+|\s+$/g, '') : '';
}

function run_cmd(cmd) {
	let p = popen(cmd, 'r');
	if (!p) return '';
	let out = p.read('all');
	p.close();
	return out || '';
}

function is_random_mac(mac) {
	if (!mac || length(mac) < 2) return false;
	let c = lc(substr(mac, 1, 1));
	return (c == '2' || c == '3' || c == '6' || c == '7' || c == 'a' || c == 'b' || c == 'e' || c == 'f');
}

function lookup_vendors(macs) {
	let result = {};
	let prefixes = {};
	let need = [];
	for (let m in macs) {
		let ml = lc(m);
		if (is_random_mac(ml)) {
			result[ml] = '随机MAC设备';
			continue;
		}
		let p = uc(replace(substr(ml, 0, 8), /:/g, ''));
		if (length(p) == 6 && !prefixes[p]) {
			prefixes[p] = true;
			push(need, p);
		}
	}
	if (length(need) > 0 && access('/usr/share/wiro/oui.txt')) {
		let pat = join('|', need);
		let out = run_cmd(`awk -F'\\t' '$1 ~ /^(${pat})$/ { print $1 "\\t" $2 }' /usr/share/wiro/oui.txt 2>/dev/null`);
		let pmap = {};
		for (let line in split(out, '\n')) {
			let kv = split(line, '\t');
			if (length(kv) >= 2) pmap[kv[0]] = trim(kv[1]);
		}
		for (let m in macs) {
			let ml = lc(m);
			if (result[ml]) continue;
			let p = uc(replace(substr(ml, 0, 8), /:/g, ''));
			if (pmap[p]) result[ml] = pmap[p];
		}
	}
	return result;
}

// Only write /tmp/dhcp.leases on Mesh/AP nodes where local LAN DHCP is disabled
let c = cursor();
c.load('dhcp');
c.load('network');
if (c.get('dhcp', 'lan', 'ignore') != '1') {
	exit(0);
}

let gw = trim(c.get('network', 'lan', 'gateway') || '');
let devices = {};

if (match(gw, /^\d+\.\d+\.\d+\.\d+$/)) {
	let cache = '/tmp/wiro_main_leases.json';
	system(`uclient-fetch -q -T 2 -O ${cache}.tmp http://${gw}/cgi-bin/wiro-mesh-sync >/dev/null 2>&1 && mv -f ${cache}.tmp ${cache}`);
	let raw = readfile(cache);
	if (raw) {
		try {
			let j = json(raw);
			if (j && j.devices) devices = j.devices;
		} catch (e) {}
	}
}

// Also merge local ARP entries (e.g. gateway itself or wired devices)
let arp = readfile('/proc/net/arp');
if (arp) {
	let lines = split(arp, '\n');
	for (let i = 1; i < length(lines); i++) {
		let p = split(trim(lines[i]), /\s+/);
		if (length(p) >= 4 && p[2] != '0x0' && p[3] != '00:00:00:00:00:00') {
			let mac = lc(p[3]);
			if (!devices[mac]) devices[mac] = { ip: p[0], host: '', alias: '', note: '' };
			else if (!devices[mac].ip) devices[mac].ip = p[0];
			if (p[0] == gw && !devices[mac].host) {
				devices[mac].host = '主路由';
			}
		}
	}
}

// Merge local custom aliases (/etc/config/wiro_devices) — highest priority
if (access('/etc/config/wiro_devices')) {
	c.load('wiro_devices');
	c.foreach('wiro_devices', 'device', (s) => {
		if (!s.mac) return;
		let mac = lc(trim(s.mac));
		if (!devices[mac]) devices[mac] = { ip: '', host: '', alias: '', note: '' };
		if (s.alias) devices[mac].alias = trim(s.alias);
		if (s.note) devices[mac].note = trim(s.note);
	});
}

let all_macs = [];
for (let mac, info in devices) {
	push(all_macs, mac);
}
let vendors = lookup_vendors(all_macs);

let expiry = time() + 86400;
let lines = [];
for (let mac, info in devices) {
	if (!info.ip || length(info.ip) == 0) continue;
	let name = info.alias || info.host || vendors[mac] || '*';
	// DHCP leases format is space-delimited; remove whitespace from name
	name = replace(trim(name), /\s+/g, '');
	if (length(name) == 0) name = '*';
	push(lines, `${expiry} ${mac} ${info.ip} ${name} 01:${mac}`);
}

let content = length(lines) > 0 ? (join('\n', lines) + '\n') : '';
writefile('/tmp/dhcp.leases.wiro', content);
system('mv -f /tmp/dhcp.leases.wiro /tmp/dhcp.leases');
