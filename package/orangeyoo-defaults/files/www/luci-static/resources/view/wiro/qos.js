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
		W.injectStyles();
		return callQosStatus();
	},

	render: function(st) {
		st = st || {};
		var cfg = st.config || {};
		var hw = st.hw || {};
		var devices = Array.isArray(st.devices) ? st.devices : [];
		var selectedVips = {};
		(Array.isArray(cfg.vip_macs) ? cfg.vip_macs : []).forEach(function(m) {
			if (m) selectedVips[String(m).toUpperCase()] = true;
		});

		var enabledChk = E('input', { 'type': 'checkbox', 'checked': cfg.enabled ? 'checked' : null });
		var upInput = E('input', {
			'type': 'number', 'min': '2', 'max': '2500', 'step': '1',
			'class': 'cbi-input-text', 'style': 'width:130px;',
			'value': String(cfg.up_mbps || 100)
		});
		var pctSelect = E('select', { 'class': 'cbi-input-select', 'style': 'width:200px;' }, [
			E('option', { 'value': '95', 'selected': (cfg.shape_pct == 95) ? 'selected' : null }, '95%（高速宽带推荐）'),
			E('option', { 'value': '92', 'selected': (!cfg.shape_pct || cfg.shape_pct == 92) ? 'selected' : null }, '92%（均衡防波动，推荐）'),
			E('option', { 'value': '85', 'selected': (cfg.shape_pct == 85) ? 'selected' : null }, '85%（极致稳 ping）')
		]);
		var smallChk = E('input', { 'type': 'checkbox', 'checked': (cfg.small_pkt_prio !== false) ? 'checked' : null });
		var udpChk = E('input', { 'type': 'checkbox', 'checked': (cfg.game_udp_prio !== false) ? 'checked' : null });
		var wmmChk = E('input', { 'type': 'checkbox', 'checked': (cfg.wmm_dscp !== false) ? 'checked' : null });

		var effSpan = E('span', { 'class': 'wiro-hint' }, '');
		function updateEff() {
			var u = Math.max(2, Math.min(2500, parseInt(upInput.value, 10) || 100));
			var p = parseInt(pctSelect.value, 10) || 92;
			effSpan.textContent = '实际 PPE 硬件整形上限：约 ' + Math.max(1, Math.floor(u * p / 100)) + ' Mbps（保留余量防止光猫缓存膨胀）';
		}
		upInput.addEventListener('input', updateEff);
		pctSelect.addEventListener('change', updateEff);
		updateEff();

		// Status summary cards
		var statusBadge = hw.active
			? W.pill('高通 PPE 硬件队列运行中', 'ok')
			: W.pill('未开启（原生直通）', 'neutral');

		var statGrid = E('div', { 'class': 'wiro-kpi-grid', 'style': 'margin-bottom:14px;' }, [
			E('div', { 'class': 'wiro-kpi' }, [
				E('div', { 'class': 'wiro-kpi-label' }, '硬件加速引擎'),
				E('div', { 'class': 'wiro-kpi-val' }, hw.active ? 'PPE-HTB 硬件队列' : '待启用'),
				E('div', { 'class': 'wiro-kpi-sub' }, '出口：' + (hw.wan_dev || 'eth1') + (hw.active ? (' · 上限 ' + (hw.eff_mbps || cfg.up_mbps || 0) + ' Mbps') : ' · 不影响万兆内网'))
			]),
			E('div', { 'class': 'wiro-kpi' }, [
				E('div', { 'class': 'wiro-kpi-label' }, '游戏 / VIP 最高优先队列 (1:10)'),
				E('div', { 'class': 'wiro-kpi-val' }, (hw.game_pkts || 0) + ' 包'),
				E('div', { 'class': 'wiro-kpi-sub' }, '累计已加速 ' + fmtBytes(hw.game_bytes || 0) + '（硬件优先插队）')
			]),
			E('div', { 'class': 'wiro-kpi' }, [
				E('div', { 'class': 'wiro-kpi-label' }, '普通 / 下载队列 (1:20)'),
				E('div', { 'class': 'wiro-kpi-val' }, (hw.norm_pkts || 0) + ' 包'),
				E('div', { 'class': 'wiro-kpi-sub' }, '累计转发 ' + fmtBytes(hw.norm_bytes || 0) + '（自动让路游戏包）')
			])
		]);

		// VIP device checklist from live client list
		var vipMapChecks = {};
		var vipBox = E('div', { 'style': 'display:flex;flex-wrap:wrap;gap:8px;margin-top:6px;' });
		if (devices.length === 0) {
			vipBox.appendChild(E('span', { 'class': 'wiro-hint' }, '当前暂无在线终端，设备连网后可在此勾选。'));
		} else {
			devices.forEach(function(d) {
				var mac = String(d.mac || '').toUpperCase();
				if (!mac) return;
				var cb = E('input', {
					'type': 'checkbox',
					'checked': selectedVips[mac] ? 'checked' : null,
					'style': 'margin-right:6px;'
				});
				vipMapChecks[mac] = cb;
				var label = d.display_name || d.alias || d.host || d.vendor || mac;
				var sub = d.ip ? (' (' + d.ip + ')') : '';
				vipBox.appendChild(E('label', {
					'style': 'display:inline-flex;align-items:center;padding:6px 10px;border:1px solid #e2e8f0;border-radius:8px;background:#f8fafc;cursor:pointer;font-size:13px;'
				}, [cb, E('span', {}, label + sub)]));
			});
		}

		// Keep any previously saved offline VIP MACs so saving doesn't silently drop them
		Object.keys(selectedVips).forEach(function(mac) {
			if (!vipMapChecks[mac]) {
				var cb = E('input', { 'type': 'checkbox', 'checked': 'checked', 'style': 'margin-right:6px;' });
				vipMapChecks[mac] = cb;
				vipBox.appendChild(E('label', {
					'style': 'display:inline-flex;align-items:center;padding:6px 10px;border:1px dashed #cbd5e1;border-radius:8px;background:#fff;cursor:pointer;font-size:13px;'
				}, [cb, E('span', {}, mac + '（离线）')]));
			}
		});

		var saveBtn = E('button', {
			'class': 'btn cbi-button cbi-button-apply',
			'click': function() {
				saveBtn.disabled = true;
				var vips = [];
				Object.keys(vipMapChecks).forEach(function(m) {
					if (vipMapChecks[m].checked) vips.push(m);
				});
				callApplyQos(
					enabledChk.checked,
					parseInt(upInput.value, 10) || 100,
					parseInt(pctSelect.value, 10) || 92,
					smallChk.checked,
					udpChk.checked,
					wmmChk.checked,
					vips
				).then(function(res) {
					saveBtn.disabled = false;
					if (res && res.ok) {
						ui.addNotification(null, E('p', res.message || '游戏低延迟设置已生效'), 'info');
						window.setTimeout(function() { window.location.reload(); }, 600);
					} else {
						ui.addNotification(null, E('p', '应用失败：' + ((res && res.error) || '未知错误')), 'error');
					}
				}).catch(function(err) {
					saveBtn.disabled = false;
					ui.addNotification(null, E('p', '请求失败：' + String(err)), 'error');
				});
			}
		}, '保存并应用');

		var formCard = E('div', { 'class': 'cbi-section wiro-card' }, [
			E('div', { 'style': 'display:flex;justify-content:space-between;align-items:center;margin-bottom:12px;' }, [
				E('h3', { 'style': 'margin:0;' }, '硬件队列与游戏优先策略'),
				statusBadge
			]),
			E('div', { 'class': 'wiro-hint', 'style': 'margin-bottom:14px;' },
				'基于高通 IPQ9574 原生 PPE 硬件队列，零 CPU 软排开销，不破坏 ECM 硬件加速，不与 OpenClash 冲突；仅优化宽带 WAN 出口，绝不限制万兆内网速度。'),

			E('div', { 'class': 'cbi-value' }, [
				E('label', { 'class': 'cbi-value-title' }, '开启游戏低延迟 (硬件 QoS)'),
				E('div', { 'class': 'cbi-value-field' }, [
					E('label', { 'style': 'display:inline-flex;align-items:center;gap:6px;cursor:pointer;' }, [
						enabledChk, E('span', {}, '启用高通 PPE 硬件优先级队列')
					])
				])
			]),

			E('div', { 'class': 'cbi-value' }, [
				E('label', { 'class': 'cbi-value-title' }, '宽带上传带宽 (Mbps)'),
				E('div', { 'class': 'cbi-value-field' }, [
					E('div', { 'style': 'display:flex;align-items:center;gap:10px;flex-wrap:wrap;' }, [
						upInput, pctSelect
					]),
					E('div', { 'style': 'margin-top:4px;' }, [effSpan])
				])
			]),

			E('div', { 'class': 'cbi-value' }, [
				E('label', { 'class': 'cbi-value-title' }, '自动优先规则'),
				E('div', { 'class': 'cbi-value-field' }, [
					E('div', { 'style': 'margin-bottom:6px;' }, [
						E('label', { 'style': 'display:inline-flex;align-items:center;gap:6px;cursor:pointer;' }, [
							smallChk, E('span', {}, '游戏/语音小包最高优先（≤ 256 字节，含 TCP ACK、DNS、手游心跳包）')
						])
					]),
					E('div', { 'style': 'margin-bottom:6px;' }, [
						E('label', { 'style': 'display:inline-flex;align-items:center;gap:6px;cursor:pointer;' }, [
							udpChk, E('span', {}, '常见游戏与语音 UDP 端口优先（王者荣耀 / LOL / 主机联机 / ICMP）')
						])
					]),
					E('div', {}, [
						E('label', { 'style': 'display:inline-flex;align-items:center;gap:6px;cursor:pointer;' }, [
							wmmChk, E('span', {}, '为 VIP 设备同步开启 Wi-Fi WMM 语音级优先（DSCP EF，无线打游戏更稳）')
						])
					])
				])
			]),

			E('div', { 'class': 'cbi-value' }, [
				E('label', { 'class': 'cbi-value-title' }, 'VIP 游戏设备（可选）'),
				E('div', { 'class': 'cbi-value-field' }, [
					E('div', { 'class': 'wiro-hint' }, '勾选你的手机/电脑/游戏主机，即使流量经过 OpenClash 代理也会走最高优先级硬件队列：'),
					vipBox
				])
			]),

			E('div', { 'style': 'margin-top:16px;display:flex;justify-content:flex-end;' }, [saveBtn])
		]);

		return E('div', { 'class': 'wiro-page' }, [
			E('h2', {}, '游戏低延迟（高通 PPE 硬件 QoS）'),
			E('div', { 'class': 'cbi-map-descr' }, '当家中有人满速下载、上传备份或观看 4K 视频时，优先放行游戏和语音数据包，防止延迟跳变（460ms）。'),
			statGrid,
			formCard
		]);
	},

	handleSave: null,
	handleSaveApply: null,
	handleReset: null
});
