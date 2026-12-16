#!/usr/bin/ucode
'use strict';

import { readfile, popen, access, stat } from 'fs';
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

function get_aliases() {
	let map = {};
	if (!access('/etc/config/wiro_devices')) return map;
	let c = cursor();
	c.load('wiro_devices');
	c.foreach('wiro_devices', 'device', (s) => {
		if (s.mac) {
			map[lc(s.mac)] = {
				alias: trim(s.alias || ''),
				note: trim(s.note || '')
			};
		}
	});
	return map;
}

function get_main_devices() {
	let c = cursor();
	c.load('dhcp');
	c.load('network');
	if (c.get('dhcp', 'lan', 'ignore') != '1') return {};
	let gw = trim(c.get('network', 'lan', 'gateway') || '');
	if (!match(gw, /^\d+\.\d+\.\d+\.\d+$/)) return {};

	let cache = '/tmp/wiro_main_leases.json';
	let st = stat(cache);
	let now = time();
	if (!st || (now - st.mtime) > 10) {
		system(`uclient-fetch -q -T 2 -O ${cache}.tmp http://${gw}/cgi-bin/wiro-mesh-sync >/dev/null 2>&1 && mv -f ${cache}.tmp ${cache}`);
	}
	let raw = readfile(cache);
	if (!raw) return {};
	try {
		let j = json(raw);
		return (j && j.devices) ? j.devices : {};
	} catch (e) {
		return {};
	}
}

function lookup_vendors(macs) {
	let result = {};
	let prefixes = {};
	let need = [];
	for (let m in macs) {
		let ml = lc(m);
		if (is_random_mac(ml)) {
			result[ml] = '随机 MAC（手机隐私地址）';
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

let raw = readfile('/dev/stdin');
if (!raw || length(trim(raw)) == 0) {
	print(ARGV[0] == '--single' ? '{"client":{}}\n' : '{"clients":[]}\n');
	exit(0);
}

let data;
try {
	data = json(raw);
} catch (e) {
	print(raw);
	exit(0);
}

let aliases = get_aliases();
let main_devs = get_main_devices();

function enrich_one(item, vendors) {
	if (!item || !item.mac) return item;
	let ml = lc(item.mac);
	let a = aliases[ml] || { alias: '', note: '' };
	let md = main_devs[ml] || { ip: '', host: '', alias: '', note: '' };
	let v = vendors[ml] || '';

	// Merge IP from main router if missing on mesh node
	if ((!item.ip || length(trim(item.ip)) == 0) && md.ip) {
		item.ip = md.ip;
	}

	let eff_alias = a.alias || md.alias || '';
	let eff_note = a.note || md.note || '';
	let real_host = (item.hostname && length(trim(item.hostname)) > 0 && item.hostname != '*') ? trim(item.hostname) : (md.host || '');

	item.alias = eff_alias;
	item.note = eff_note;
	item.vendor = v;
	item.device_name = real_host;
	item.is_random_mac = is_random_mac(ml);

	// Priority: custom alias > concrete device hostname > OUI brand > unknown
	if (eff_alias && length(eff_alias) > 0) {
		item.hostname = eff_alias;
	} else if (real_host && length(real_host) > 0) {
		item.hostname = real_host;
	} else if (v && length(v) > 0) {
		item.hostname = v;
	} else {
		item.hostname = '未知设备';
	}
	return item;
}

if (ARGV[0] == '--single') {
	let obj = data.client ? data.client : data;
	let vendors = obj.mac ? lookup_vendors([obj.mac]) : {};
	enrich_one(obj, vendors);
	print(sprintf('%J\n', { client: obj }));
} else if (ARGV[0] == '--quickstart') {
	let devs = (data.result && data.result.devices) ? data.result.devices : null;
	if (devs) {
		let macs = [];
		for (let d in devs) {
			if (d && d.mac) push(macs, d.mac);
		}
		let vendors = lookup_vendors(macs);
		let c_net = cursor();
		c_net.load('network');
		let gw = trim(c_net.get('network', 'lan', 'gateway') || '');
		for (let d in devs) {
			if (!d || !d.mac) continue;
			let ml = lc(d.mac);
			let a = aliases[ml] || { alias: '', note: '' };
			let md = main_devs[ml] || { ip: '', host: '', alias: '', note: '' };
			let v = vendors[ml] || '';
			let eff_alias = a.alias || md.alias || '';
			let real_host = (d.hostname && length(trim(d.hostname)) > 0 && d.hostname != '*') ? trim(d.hostname) : (md.host || '');
			if (length(real_host) == 0 && gw && d.ip == gw) real_host = '主路由';
			if (eff_alias && length(eff_alias) > 0) {
				d.hostname = eff_alias;
			} else if (real_host && length(real_host) > 0) {
				d.hostname = real_host;
			} else if (v && length(v) > 0) {
				d.hostname = v;
			} else if (d.vendor && length(trim(d.vendor)) > 0) {
				d.hostname = trim(d.vendor);
			}
			if (v && length(v) > 0 && (!d.vendor || length(trim(d.vendor)) == 0)) {
				d.vendor = v;
			}
		}
	}
	print(sprintf('%J\n', data));
} else {
	let list = data.clients || [];
	let macs = [];
	for (let item in list) {
		if (item && item.mac) push(macs, item.mac);
	}
	let vendors = lookup_vendors(macs);
	for (let item in list) {
		enrich_one(item, vendors);
	}
	data.clients = list;
	print(sprintf('%J\n', data));
}
