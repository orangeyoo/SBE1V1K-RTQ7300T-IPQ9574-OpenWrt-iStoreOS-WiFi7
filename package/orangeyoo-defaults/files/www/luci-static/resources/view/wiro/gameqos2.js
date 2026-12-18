'use strict';
'require view';
'require rpc';
'require ui';
'require wiro.ui as W';

var callQosStatus = rpc.declare({
	object: 'sbe-toolbox',
	method: 'qos_status',
	expect: {}
});

var callApplyQos = rpc.declare({
	object: 'sbe-toolbox',
	method: 'apply_qos',
	params: ['enabled', 'up_mbps', 'shape_pct', 'small_pkt_prio', 'game_udp_prio', 'wmm_dscp', 'vip_macs'],
	expect: {}
});

function fmtBytes(b) {
	b = Number(b) || 0;
	if (b >= 1073741824) return (b / 1073741824).toFixed(2) + ' GB';
	if (b >= 1048576) return (b / 1048576).toFixed(1) + ' MB';
	if (b >= 1024) return (b / 1024).toFixed(1) + ' KB';
	return b + ' B';
}

return view.extend({
	load: function() {
		W.injectStyle();
		return callQosStatus();
	},

	render: function(st) {
		st = st || {};
		var cfg = st.config || {};
		var hw = st.hw || {};
		var devices = Array.isArray(st.devices) ? st.devices : [];

		// Track selected VIP MACs
		var selectedVips = {};
		(Array.isArray(cfg.vip_macs) ? cfg.vip_macs : []).forEach(function(m) {
			if (m) selectedVips[String(m).toUpperCase()] = true;
		});

		// Mode: 'off' | 'balanced' (92%) | 'strict' (85%)
		var curMode = !cfg.enabled ? 'off' : ((cfg.shape_pct && cfg.shape_pct <= 85) ? 'strict' : 'balanced');

		var upInput = E('input', {
			'type': 'number', 'min': '2', 'max': '2500', 'step': '1',
			'class': 'cbi-input-text', 'style': 'width:120px;',
			'value': String(cfg.up_mbps || 50)
		});
		var autoGameChk = E('input', {
			'type': 'checkbox',
			'checked': (cfg.small_pkt_prio !== false || cfg.game_udp_prio !== false) ? 'checked' : null
		});

		// Mode cards (identical layout to wiro/roaming.js)
		var modes = [
			{
				id: 'off',
				title: '关闭加速',
				tag: '默认',
				tone: 'muted',
				desc: '不做限速和排队，按原样全速转发（不影响日常上网和测速）。'
			},
			{
				id: 'balanced',
				title: '游戏优先',
				tag: '推荐',
				tone: 'ok',
				desc: '家里有人下载或看 4K 视频时，自动让游戏和语音先走，防止 460ms 跳 Ping。'
			},
			{
				id: 'strict',
				title: '极致稳 Ping',
				tag: '小上传推荐',
				tone: 'info',
				desc: '留出更多上传余量，适合宽带上传 ≤ 100Mbps 的家庭，延迟波动最小。'
			}
		];

		var modeCards = {};
		var detailWrap = E('div', {});

		function updateModeUI() {
			Object.keys(modeCards).forEach(function(id) {
				modeCards[id].classList.toggle('is-active', id === curMode);
			});
			detailWrap.style.display = (curMode === 'off') ? 'none' : '';
		}

		var choiceGrid = E('div', { 'class': 'wiro-choices' }, modes.map(function(m) {
			var card = E('div', {
				'class': 'wiro-choice' + (m.id === curMode ? ' is-active' : ''),
				'click': function() {
					curMode = m.id;
					updateModeUI();
				}
			}, [
				E('div', { 'class': 'wiro-choice-head' }, [
					E('span', {}, m.title),
					W.pill(m.tag, m.tone)
				]),
				E('div', { 'class': 'wiro-choice-desc' }, m.desc)
			]);
			modeCards[m.id] = card;
			return card;
		}));

		// Concise live status line (only prominent when enabled)
		var statusBadge = hw.active
			? W.pill('已开启 · 游戏优先已放行 ' + (hw.game_pkts || 0) + ' 包（' + fmtBytes(hw.game_bytes || 0) + '）', 'ok')
			: W.pill('当前未开启', 'muted');

		detailWrap.appendChild(E('div', { 'class': 'cbi-value', 'style': 'margin-top:12px;' }, [
			E('label', { 'class': 'cbi-value-title' }, '宽带上传速度 (Mbps)'),
			E('div', { 'class': 'cbi-value-field' }, [
				E('div', { 'style': 'display:flex;align-items:center;gap:8px;' }, [
					upInput,
					E('span', { 'style': 'opacity:0.75;font-size:13px;' }, 'Mbps')
				]),
				E('div', { 'class': 'cbi-value-description' }, '填写你家宽带的实际上传速度（普通千兆宽带一般填 30～100；不确定可先填 50）。只控制外网上传，不影响内网万兆传文件。')
			])
		]));

		detailWrap.appendChild(E('div', { 'class': 'cbi-value' }, [
			E('label', { 'class': 'cbi-value-title' }, '自动识别游戏和语音'),
			E('div', { 'class': 'cbi-value-field' }, [
				E('label', { 'style': 'display:inline-flex;align-items:center;gap:6px;cursor:pointer;' }, [
					autoGameChk,
					E('span', {}, '开启（自动优先放行王者荣耀、LOL、主机联机与微信语音，不与代理冲突）')
				])
			])
		]));

		updateModeUI();

		// Build device list: online devices + any saved offline VIPs; VIPs sorted to top
		var devList = devices.slice();
		var knownMacs = {};
		devList.forEach(function(d) { knownMacs[String(d.mac || '').toUpperCase()] = true; });
		Object.keys(selectedVips).forEach(function(mac) {
			if (!knownMacs[mac]) {
				devList.push({ mac: mac, ip: '', host: '', alias: '', vendor: '', display_name: mac, offline: true });
			}
		});
		devList.sort(function(a, b) {
			var av = selectedVips[String(a.mac || '').toUpperCase()] ? 1 : 0;
			var bv = selectedVips[String(b.mac || '').toUpperCase()] ? 1 : 0;
			if (av !== bv) return bv - av;
			return String(a.ip || '999').localeCompare(String(b.ip || '999'));
		});

		var vipChecks = {};
		var vipStatusCells = {};

		var devTable = E('table', { 'class': 'table' }, [
			E('tr', { 'class': 'tr table-titles' }, [
				E('th', { 'class': 'th' }, '设备名称 / 品牌'),
				E('th', { 'class': 'th' }, 'IP / MAC 地址'),
				E('th', { 'class': 'th' }, '加速状态'),
				E('th', { 'class': 'th right' }, '优先加速')
			])
		]);

		if (devList.length === 0) {
			devTable.appendChild(E('tr', { 'class': 'tr placeholder' }, [
				E('td', { 'class': 'td', 'colspan': '4' }, '当前暂无在线设备')
			]));
		} else {
			devList.forEach(function(d) {
				var mac = String(d.mac || '').toUpperCase();
				var isVip = !!selectedVips[mac];
				var name = d.display_name || d.alias || d.host || d.vendor || mac;
				var showVendor = d.vendor && !W.sameLabel(name, d.vendor);

				var nameCell = E('td', { 'class': 'td', 'style': 'text-align:left;' }, [
					E('div', { 'style': 'display:flex;align-items:center;gap:6px;flex-wrap:wrap;' }, [
						E('strong', {}, name),
						showVendor ? W.pill(d.vendor, d.is_random_mac ? 'warn' : 'info') : '',
						d.offline ? W.pill('离线', 'muted') : ''
					])
				]);

				var ipMacCell = E('td', { 'class': 'td', 'style': 'text-align:left;font-size:12.5px;opacity:0.82;' }, [
					E('div', {}, d.ip || '未分配 IP'),
					E('div', { 'style': 'font-family:monospace;font-size:11.5px;opacity:0.75;' }, mac)
				]);

				var stCell = E('td', { 'class': 'td' }, [
					isVip ? W.pill('游戏优先', 'ok') : W.pill('普通', 'muted')
				]);
				vipStatusCells[mac] = stCell;

				var cb = E('input', {
					'type': 'checkbox',
					'checked': isVip ? 'checked' : null,
					'style': 'margin-right:6px;cursor:pointer;'
				});
				cb.addEventListener('change', function() {
					stCell.innerHTML = '';
					stCell.appendChild(cb.checked ? W.pill('游戏优先', 'ok') : W.pill('普通', 'muted'));
				});
				vipChecks[mac] = cb;

				var actCell = E('td', { 'class': 'td right' }, [
					E('label', { 'style': 'display:inline-flex;align-items:center;cursor:pointer;font-size:13px;white-space:nowrap;' }, [
						cb, E('span', {}, '设为优先')
					])
				]);

				devTable.appendChild(E('tr', { 'class': 'tr' }, [nameCell, ipMacCell, stCell, actCell]));
			});
		}

		function doSave(btn) {
			btn.disabled = true;
			var vips = [];
			Object.keys(vipChecks).forEach(function(m) {
				if (vipChecks[m].checked) vips.push(m);
			});
			var enabled = (curMode !== 'off');
			var pct = (curMode === 'strict') ? 85 : 92;
			var autoOn = autoGameChk.checked;
			callApplyQos(
				enabled,
				parseInt(upInput.value, 10) || 50,
				pct,
				autoOn,
				autoOn,
				true,
				vips
			).then(function(res) {
				btn.disabled = false;
				if (res && res.ok) {
					ui.addNotification(null, E('p', res.message || '设置已生效'), 'info');
					window.setTimeout(function() { window.location.reload(); }, 600);
				} else {
					ui.addNotification(null, E('p', '保存失败：' + ((res && res.error) || '未知错误')), 'error');
				}
			}).catch(function(err) {
				btn.disabled = false;
				ui.addNotification(null, E('p', '请求失败：' + String(err)), 'error');
			});
		}

		var saveBtn = E('button', {
			'class': 'btn cbi-button cbi-button-apply',
			'click': function() { doSave(saveBtn); }
		}, '保存并应用');

		var modeSection = E('div', { 'class': 'cbi-section' }, [
			E('div', { 'class': 'wiro-sec-head' }, [
				E('div', {}, [
					E('h3', {}, '加速模式'),
					E('div', { 'class': 'wiro-sec-sub' }, '选一个适合你家的模式，点击底部「保存并应用」即刻生效（高通硬件队列加速，不占 CPU）')
				]),
				statusBadge
			]),
			E('div', { 'class': 'wiro-pad' }, [
				choiceGrid,
				detailWrap
			]),
			E('div', { 'class': 'wiro-actions' }, [saveBtn])
		]);

		var devSection = E('div', { 'class': 'cbi-section' }, [
			E('div', { 'class': 'wiro-sec-head' }, [
				E('div', {}, [
					E('h3', {}, '优先加速的设备（可选）'),
					E('div', { 'class': 'wiro-sec-sub' }, '勾选你用来打游戏的手机、电脑或游戏主机（共 ' + devList.length + ' 台设备），勾选后点击上方「保存并应用」')
				])
			]),
			E('div', { 'class': 'wiro-pad' }, [devTable])
		]);

		return E('div', { 'class': 'cbi-map' }, [
			E('h2', { 'name': 'content' }, '游戏低延迟'),
			E('div', { 'class': 'cbi-map-descr' }, '家里有人下载或看高清视频时，自动优先放行游戏和语音，减少延迟跳变与 460ms 卡顿。'),
			modeSection,
			devSection
		]);
	},

	handleSave: null,
	handleSaveApply: null,
	handleReset: null
});
