'use strict';
'require view';
'require rpc';
'require ui';
'require wiro.ui as W';

var callStatus = rpc.declare({
	object: 'sbe-toolbox',
	method: 'status',
	expect: {}
});

var callApplyMesh = rpc.declare({
	object: 'sbe-toolbox',
	method: 'apply_mesh',
	params: ['role', 'mesh_id', 'mesh_key', 'channel', 'htmode', 'node_ip', 'main_gw', 'node_slot'],
	expect: {}
});

function renderMeshPage(mesh, onRefresh) {
	mesh = mesh || {};
	var cfg = mesh.config || {};
	var rt = mesh.runtime;
	var peers = mesh.peers || [];

	var roleText = mesh.role === 'main' ? 'Mesh 主路由' : (mesh.role === 'node' ? 'Mesh 子路由' : '单机模式（未启用 Mesh）');
	var connected = peers.some(function(p) { return p.plink === 'ESTAB'; });
	var bannerTone = mesh.role === 'standalone' ? 'muted' : (connected ? 'ok' : 'warn');
	var bannerSub;
	if (mesh.role === 'standalone') {
		bannerSub = '当前未开启 6GHz 无线回程。如果家中有两台及以上 SBE1V1K，可在下方一键开启 Mesh 组网。';
	} else if (connected) {
		var best = peers[0];
		var sig = W.signalInfo(best.signal);
		bannerSub = '已通过 6GHz ' + (rt ? rt.width : cfg.htmode) + ' 稳定连接 ' + peers.length + ' 台节点，当前信号' + sig.text + '。';
	} else {
		bannerSub = '6GHz Mesh 已开启（名称：' + (cfg.mesh_id || '-') + '），正在等待另一台同名称、同密码的 SBE1V1K 上线连接。';
	}

	var peerTable = peers.length ? E('table', { 'class': 'table' }, [
		E('tr', { 'class': 'tr table-titles' }, [
			E('th', { 'class': 'th' }, '已连接节点'),
			E('th', { 'class': 'th' }, '连接状态'),
			E('th', { 'class': 'th' }, '信号质量'),
			E('th', { 'class': 'th' }, '实时协商速率')
		])
	].concat(peers.map(function(p) {
		var sig = W.signalInfo(p.signal);
		return E('tr', { 'class': 'tr' }, [
			E('td', { 'class': 'td' }, E('code', {}, p.mac)),
			E('td', { 'class': 'td' }, p.plink === 'ESTAB' ? W.pill('已连接', 'ok') : W.pill(p.plink || '连接中', 'warn')),
			E('td', { 'class': 'td' }, W.pill(sig.text, sig.tone)),
			E('td', { 'class': 'td' }, [
				E('div', {}, '发送：' + W.formatRate(p.tx_rate)),
				E('div', { 'style': 'opacity:0.78;' }, '接收：' + W.formatRate(p.rx_rate))
			])
		]);
	}))) : E('div', { 'style': 'font-size:13px;opacity:0.72;padding:6px 0;' }, '暂无已连接的 6GHz Mesh 节点。');

	var secStatus = E('div', { 'class': 'cbi-section' }, [
		E('h3', {}, '当前组网状态'),
		E('div', { 'class': 'wiro-pad' }, [
			E('div', { 'class': 'wiro-banner', 'data-tone': bannerTone }, [
				E('div', {}, [
					E('div', { 'class': 'wiro-banner-title' }, [
						E('span', { 'class': 'wiro-dot', 'data-tone': bannerTone }),
						E('span', {}, '当前身份：' + roleText)
					]),
					E('div', { 'class': 'wiro-banner-sub' }, bannerSub)
				]),
				E('button', {
					'class': 'btn cbi-button cbi-button-action wiro-btn-sm',
					'click': onRefresh
				}, '刷新状态')
			])
		]),
		peerTable
	]);

	// Interactive role selector
	var selectedRole = mesh.role || 'standalone';
	var roleDefs = [
		{ id: 'main', title: '主路由', tag: '接光猫', desc: '连接宽带光猫拨号上网，作为全屋网络核心，向子路由分发网络。' },
		{ id: 'node', title: '子路由', tag: '扩展信号', desc: '放在客厅、卧室或楼上，通过 6GHz 无线高速连接主路由（自动关 DHCP 并错开信道）。' },
		{ id: 'standalone', title: '单机模式', tag: '不组网', desc: '只有一台路由器时选择此项，关闭 6GHz 无线回程。' }
	];

	var idInput = E('input', { 'type': 'text', 'class': 'cbi-input-text', 'value': cfg.mesh_id || 'sbe1v1k-bh', 'placeholder': '例如 sbe1v1k-bh' });
	var keyInput = E('input', { 'type': 'password', 'class': 'cbi-input-text', 'value': '', 'placeholder': cfg.has_key ? '留空表示保持当前密码不变' : '请输入至少 8 位密码' });
	var chSel = E('select', { 'class': 'cbi-input-select' }, [
		E('option', { 'value': '37', 'selected': String(cfg.channel) === '37' ? '' : null }, '信道 37（默认推荐）'),
		E('option', { 'value': '101', 'selected': String(cfg.channel) === '101' ? '' : null }, '信道 101'),
		E('option', { 'value': '165', 'selected': String(cfg.channel) === '165' ? '' : null }, '信道 165')
	]);
	var htSel = E('select', { 'class': 'cbi-input-select' }, [
		E('option', { 'value': 'EHT320', 'selected': cfg.htmode === 'EHT320' ? '' : null }, '320 MHz 极速回程（推荐，隔一堵墙内速度最快）'),
		E('option', { 'value': 'EHT160', 'selected': cfg.htmode === 'EHT160' ? '' : null }, '160 MHz 穿墙模式（距离较远或隔两堵墙时选）')
	]);
	var nodeIpInput = E('input', { 'type': 'text', 'class': 'cbi-input-text', 'value': mesh.lan_ip || '', 'placeholder': '例如 192.168.50.2' });
	var mainGwInput = E('input', { 'type': 'text', 'class': 'cbi-input-text', 'value': mesh.lan_gw || '', 'placeholder': '例如 192.168.50.1' });
	var slotSel = E('select', { 'class': 'cbi-input-select' }, [
		E('option', { 'value': '1' }, '第 1 台子路由（自动使用 2.4G 信道 6 / 5G 信道 149）'),
		E('option', { 'value': '2' }, '第 2 台子路由（自动使用 2.4G 信道 11 / 5G 信道 149）')
	]);

	var nodeExtra = E('div', {}, [
		E('div', { 'class': 'cbi-value' }, [
			E('label', { 'class': 'cbi-value-title' }, '主路由 IP 地址'),
			E('div', { 'class': 'cbi-value-field' }, [
				mainGwInput,
				E('div', { 'class': 'cbi-value-description' }, '填写主路由的后台地址（例如 192.168.50.1）。')
			])
		]),
		E('div', { 'class': 'cbi-value' }, [
			E('label', { 'class': 'cbi-value-title' }, '本机管理 IP'),
			E('div', { 'class': 'cbi-value-field' }, [
				nodeIpInput,
				E('div', { 'class': 'cbi-value-description' }, '给这台子路由分配一个不冲突的固定地址（例如 192.168.50.2），方便以后进后台；留空则保持当前地址。')
			])
		]),
		E('div', { 'class': 'cbi-value' }, [
			E('label', { 'class': 'cbi-value-title' }, '子路由编号'),
			E('div', { 'class': 'cbi-value-field' }, [
				slotSel,
				E('div', { 'class': 'cbi-value-description' }, '用于自动错开主路由的 2.4G/5G 信道，避免多台路由器互相干扰。')
			])
		])
	]);

	var meshFields = E('div', {}, [
		E('div', { 'class': 'cbi-value' }, [
			E('label', { 'class': 'cbi-value-title' }, '组网名称 (Mesh ID)'),
			E('div', { 'class': 'cbi-value-field' }, [
				idInput,
				E('div', { 'class': 'cbi-value-description' }, '主路由和所有子路由必须填写完全相同的名称。')
			])
		]),
		E('div', { 'class': 'cbi-value' }, [
			E('label', { 'class': 'cbi-value-title' }, '组网密码'),
			E('div', { 'class': 'cbi-value-field' }, [
				keyInput,
				E('div', { 'class': 'cbi-value-description' }, cfg.has_key ? '当前已设置密码，留空则继续沿用原密码。' : '至少 8 位，主路由与子路由必须一致。')
			])
		]),
		E('div', { 'class': 'cbi-value' }, [
			E('label', { 'class': 'cbi-value-title' }, '6GHz 回程频宽'),
			E('div', { 'class': 'cbi-value-field' }, [ htSel ])
		]),
		E('div', { 'class': 'cbi-value' }, [
			E('label', { 'class': 'cbi-value-title' }, '6GHz 信道'),
			E('div', { 'class': 'cbi-value-field' }, [
				chSel,
				E('div', { 'class': 'cbi-value-description' }, '所有参与组网的路由器必须选择相同的 6GHz 信道。')
			])
		]),
		nodeExtra
	]);

	var standaloneHint = E('div', { 'class': 'wiro-pad', 'style': 'font-size:13px;opacity:0.78;' }, '点击下方「保存并应用」后，将关闭 6GHz Mesh 回程，不会影响你现有的 2.4G / 5G 无线名称和密码。');

	function syncVisibility() {
		meshFields.style.display = (selectedRole === 'standalone') ? 'none' : '';
		nodeExtra.style.display = (selectedRole === 'node') ? '' : 'none';
		standaloneHint.style.display = (selectedRole === 'standalone') ? '' : 'none';
	}

	var choiceCards = roleDefs.map(function(d) {
		var el = E('div', {
			'class': 'wiro-choice' + (d.id === selectedRole ? ' is-active' : ''),
			'click': function() {
				selectedRole = d.id;
				choiceCards.forEach(function(c, idx) {
					c.className = 'wiro-choice' + (roleDefs[idx].id === selectedRole ? ' is-active' : '');
				});
				syncVisibility();
			}
		}, [
			E('div', { 'class': 'wiro-choice-head' }, [
				E('span', {}, d.title),
				W.pill(d.tag, d.id === 'standalone' ? 'muted' : 'info')
			]),
			E('div', { 'class': 'wiro-choice-desc' }, d.desc)
		]);
		return el;
	});

	syncVisibility();

	var applyBtn = E('button', {
		'class': 'btn cbi-button cbi-button-apply',
		'click': ui.createHandlerFn(this, function() {
			if (!confirm('确认保存并应用 6GHz Mesh 设置吗？\n\n无线接口将重载，期间 Wi-Fi 会短暂中断约 5~10 秒。'))
				return;
			return callApplyMesh(
				selectedRole,
				idInput.value.trim(),
				keyInput.value,
				chSel.value,
				htSel.value,
				nodeIpInput.value.trim(),
				mainGwInput.value.trim(),
				parseInt(slotSel.value, 10) || 1
			).then(function(res) {
				if (res && res.ok) {
					ui.addNotification(null, E('p', res.message || 'Mesh 配置已应用'), 'info');
				} else {
					ui.addNotification(null, E('p', (res && res.error) || '应用失败，请检查参数'), 'error');
				}
			});
		})
	}, '保存并应用');

	var secConfig = E('div', { 'class': 'cbi-section' }, [
		E('h3', {}, '组网向导'),
		E('div', { 'class': 'cbi-section-descr' }, '第 1 步：点选这台路由器的身份；第 2 步：核对下方参数并保存。'),
		E('div', { 'class': 'cbi-value' }, [
			E('label', { 'class': 'cbi-value-title' }, '本机角色'),
			E('div', { 'class': 'cbi-value-field' }, [
				E('div', { 'class': 'wiro-choices' }, choiceCards)
			])
		]),
		meshFields,
		standaloneHint,
		E('div', { 'class': 'cbi-value' }, [
			E('label', { 'class': 'cbi-value-title' }, ''),
			E('div', { 'class': 'cbi-value-field' }, [ applyBtn ])
		])
	]);

	var secTips = E('div', { 'class': 'cbi-section' }, [
		E('h3', {}, '新手组网 3 步说明'),
		E('div', { 'class': 'wiro-pad' }, [
			E('ol', { 'class': 'wiro-tips' }, [
				E('li', {}, '先登录接光猫的那台主路由，在此页面选择「主路由」，设置好组网名称和密码后保存。'),
				E('li', {}, '再登录子路由，选择「子路由」，填写与主路由完全一致的组网名称和密码，填好主路由 IP 后保存。'),
				E('li', {}, '把子路由摆放到目标房间通电，等待约 30 秒，上方列表出现「已连接」即组网成功（无需再插网线）。')
			])
		])
	]);

	return E('div', {}, [ secStatus, secConfig, secTips ]);
}

return view.extend({
	load: function() {
		W.injectStyle();
		return callStatus();
	},

	render: function(data) {
		var container = E('div', {});
		var doRefresh = ui.createHandlerFn(this, function() {
			return callStatus().then(function(fresh) {
				container.innerHTML = '';
				container.appendChild(renderMeshPage(fresh && fresh.mesh, doRefresh));
			});
		});

		container.appendChild(renderMeshPage(data && data.mesh, doRefresh));

		return E('div', { 'class': 'cbi-map' }, [
			E('h2', {}, '6GHz Mesh 组网'),
			E('div', { 'class': 'cbi-map-descr' }, '使用独立的 6GHz 频段在多台 SBE1V1K 之间建立高速无线回程，不占用 5G 手机上网带宽。'),
			container
		]);
	},

	handleSaveApply: null,
	handleSave: null,
	handleReset: null
});
