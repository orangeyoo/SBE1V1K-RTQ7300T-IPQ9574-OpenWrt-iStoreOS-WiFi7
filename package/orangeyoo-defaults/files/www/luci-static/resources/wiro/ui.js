'use strict';
'require baseclass';

function injectStyle() {
	if (document.getElementById('wiro-argon-style'))
		return;
	document.head.appendChild(E('style', { 'id': 'wiro-argon-style' }, [
		'.wiro-pad { padding:4px 24px 18px; }',
		'@media (max-width: 768px) { .wiro-pad { padding:4px 14px 14px; } }',
		'.wiro-sec-head { display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:10px; padding:14px 24px 8px; }',
		'.wiro-sec-head h3 { margin:0 !important; padding:0 !important; }',
		'.wiro-sec-sub { font-size:12.5px; opacity:0.72; margin-top:3px; }',
		'.wiro-banner { display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:12px; padding:14px 18px; border-radius:8px; background:var(--background-color-low, rgba(128,128,128,0.06)); border:1px solid var(--border-color-low, rgba(128,128,128,0.14)); border-left:4px solid var(--primary, #5e72e4); margin-bottom:14px; max-width:960px; }',
		'.wiro-banner[data-tone="ok"] { border-left-color:#2dce89; }',
		'.wiro-banner[data-tone="warn"] { border-left-color:#fb6340; }',
		'.wiro-banner[data-tone="crit"] { border-left-color:#f5365c; }',
		'.wiro-banner[data-tone="muted"] { border-left-color:#8898aa; }',
		'.wiro-banner-title { font-size:15px; font-weight:700; display:flex; align-items:center; gap:8px; }',
		'.wiro-banner-sub { font-size:13px; opacity:0.78; margin-top:4px; line-height:1.5; }',
		'.wiro-dot { width:9px; height:9px; border-radius:50%; display:inline-block; flex-shrink:0; background:#8898aa; }',
		'.wiro-dot[data-tone="ok"] { background:#2dce89; box-shadow:0 0 0 3px rgba(45,206,137,0.2); }',
		'.wiro-dot[data-tone="warn"] { background:#fb6340; box-shadow:0 0 0 3px rgba(251,99,64,0.2); }',
		'.wiro-dot[data-tone="crit"] { background:#f5365c; box-shadow:0 0 0 3px rgba(245,54,92,0.2); }',
		'.wiro-dot[data-tone="info"] { background:#11cdef; box-shadow:0 0 0 3px rgba(17,205,239,0.2); }',
		'.wiro-stats { display:grid; grid-template-columns:repeat(auto-fit, minmax(200px, 1fr)); gap:12px; max-width:960px; }',
		'.wiro-stat { padding:14px 16px; border-radius:8px; background:var(--background-color-low, rgba(128,128,128,0.05)); border:1px solid var(--border-color-low, rgba(128,128,128,0.14)); }',
		'.wiro-stat-label { font-size:12px; opacity:0.72; margin-bottom:6px; }',
		'.wiro-stat-val { font-size:20px; font-weight:700; line-height:1.2; font-variant-numeric:tabular-nums; }',
		'.wiro-stat-hint { font-size:12px; opacity:0.7; margin-top:6px; }',
		'.wiro-bar-wrap { margin-top:8px; }',
		'.wiro-bar-track { height:7px; border-radius:999px; background:var(--border-color-low, rgba(128,128,128,0.18)); overflow:hidden; }',
		'.wiro-bar-fill { height:100%; border-radius:999px; transition:width .35s ease; background:linear-gradient(90deg, #2dce89, #2dcecc); }',
		'.wiro-bar-fill[data-tone="warn"] { background:linear-gradient(90deg, #fb6340, #fbb140); }',
		'.wiro-bar-fill[data-tone="crit"] { background:linear-gradient(90deg, #f5365c, #f56036); }',
		'.wiro-pill { display:inline-block; padding:2px 8px; border-radius:999px; font-size:12px; font-weight:600; line-height:1.4; white-space:nowrap; }',
		'.wiro-pill[data-tone="ok"] { background:rgba(45,206,137,0.16); color:#1aae6f; }',
		'.wiro-pill[data-tone="info"] { background:rgba(94,114,228,0.16); color:#5e72e4; }',
		'.wiro-pill[data-tone="warn"] { background:rgba(251,99,64,0.16); color:#d9532f; }',
		'.wiro-pill[data-tone="crit"] { background:rgba(245,54,92,0.16); color:#d9254a; }',
		'.wiro-pill[data-tone="muted"] { background:rgba(136,152,170,0.15); color:inherit; opacity:0.85; }',
		'.wiro-choices { display:grid; grid-template-columns:repeat(3, minmax(0, 1fr)); gap:10px; max-width:680px; width:100%; margin:2px 0 4px; }',
		'@media (max-width: 720px) { .wiro-choices { grid-template-columns:1fr; } }',
		'.wiro-choice { cursor:pointer; padding:10px 12px; border-radius:8px; border:1.5px solid var(--border-color-low, rgba(128,128,128,0.24)); background:var(--background-color-low, rgba(128,128,128,0.03)); transition:border-color .16s, background .16s; user-select:none; text-align:left; }',
		'.wiro-choice:hover { border-color:var(--primary, #5e72e4); }',
		'.wiro-choice.is-active { border-color:var(--primary, #5e72e4); background:rgba(94,114,228,0.08); box-shadow:0 0 0 1px rgba(94,114,228,0.25); }',
		'.wiro-choice-head { display:flex; align-items:center; justify-content:space-between; gap:6px; font-size:13.5px; font-weight:700; margin-bottom:4px; }',
		'.wiro-choice-desc { font-size:12px; opacity:0.75; line-height:1.45; }',
		'.wiro-btn-sm { padding:4px 12px !important; font-size:12.5px !important; line-height:1.5 !important; min-width:auto !important; height:auto !important; }',
		'.wiro-actions { padding:12px 24px 18px; display:flex; justify-content:flex-start; gap:10px; }',
		'.wiro-tips { margin:0; padding-left:20px; line-height:1.85; font-size:13px; opacity:0.85; }',
		'.wiro-modal-kv { width:100%; border-collapse:collapse; margin-bottom:16px; font-size:13px; }',
		'.wiro-modal-kv tr { border-bottom:1px solid var(--border-color-low, rgba(128,128,128,0.14)); }',
		'.wiro-modal-kv td { padding:8px 6px; text-align:left !important; vertical-align:middle; }',
		'.wiro-modal-kv td:first-child { width:112px; opacity:0.72; font-weight:600; white-space:nowrap; }',
		'.wiro-modal-field { margin-bottom:14px; text-align:left; }',
		'.wiro-modal-label { display:block; font-size:13px; font-weight:600; margin-bottom:6px; text-align:left; }',
		'.wiro-modal-input { width:100% !important; max-width:100% !important; box-sizing:border-box; }',
		'.wiro-modal-hint { font-size:12px; opacity:0.7; margin-top:4px; line-height:1.45; }'
	].join('\n')));
}

function pill(text, tone) {
	return E('span', { 'class': 'wiro-pill', 'data-tone': tone || 'muted' }, text);
}

function signalInfo(rssi) {
	if (rssi == null || rssi === 0)
		return { text: '未知', tone: 'muted' };
	if (rssi >= -60)
		return { text: '极佳 (' + rssi + ' dBm)', tone: 'ok' };
	if (rssi >= -72)
		return { text: '良好 (' + rssi + ' dBm)', tone: 'info' };
	if (rssi >= -80)
		return { text: '较弱 (' + rssi + ' dBm)', tone: 'warn' };
	return { text: '很弱 (' + rssi + ' dBm)', tone: 'crit' };
}

function formatRate(raw) {
	if (!raw) return '-';
	var m = String(raw).match(/([\d.]+)\s*MBit\/s/i);
	if (!m) return raw;
	var mbps = parseFloat(m[1]);
	var speed = mbps >= 1000 ? (mbps / 1000).toFixed(2) + ' Gbps' : Math.round(mbps) + ' Mbps';
	var gen = '';
	if (/EHT-MCS/i.test(raw)) gen = 'Wi-Fi 7';
	else if (/HE-MCS/i.test(raw)) gen = 'Wi-Fi 6';
	else if (/VHT-MCS/i.test(raw)) gen = 'Wi-Fi 5';
	var bw = String(raw).match(/(\d+MHz)/i);
	var extra = [];
	if (gen) extra.push(gen);
	if (bw) extra.push(bw[1]);
	return extra.length ? (speed + ' (' + extra.join(' · ') + ')') : speed;
}

function formatDateCN(mmYYYY) {
	var m = String(mmYYYY || '').match(/^(\d{1,2})\/(\d{4})$/);
	if (m) return m[2] + ' 年 ' + m[1] + ' 月';
	return mmYYYY || '-';
}

function sameLabel(a, b) {
	return String(a || '').replace(/\s+/g, '').toLowerCase() === String(b || '').replace(/\s+/g, '').toLowerCase();
}

return baseclass.extend({
	injectStyle: injectStyle,
	pill: pill,
	signalInfo: signalInfo,
	formatRate: formatRate,
	formatDateCN: formatDateCN,
	sameLabel: sameLabel
});
