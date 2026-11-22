'use strict';
'require view';
'require form';
'require rpc';
'require uci';
'require ui';
'require mosdns.v2 as v2';

const getInterfaceDNS = rpc.declare({object:'luci.mosdns', method:'get_interface_dns', expect:{'':{}}});

return view.extend({
	load: function() { return Promise.all([uci.load('mosdns'), L.resolveDefault(getInterfaceDNS(), {})]); },
	render: function(data) {
		const dns = data[1];
		let interfaceDNSText = _('Unable to read interface DNS.');
		if (Array.isArray(dns.servers) && dns.servers.length) {
			interfaceDNSText = dns.servers.join(' ');
			if (dns.fallback === true)
				interfaceDNSText = _('Fallback DNS: %s').format(interfaceDNSText);
		}
		const m = new form.Map('mosdns', _('DNS groups'), _('Manage upstream DNS servers for routing rules.'));
		let s = m.section(form.NamedSection, 'config', 'mosdns');
		let o = v2.groups(s.option(form.ListValue, '_default_group', _('Default DNS group'), _('Used when no routing rule returns an answer.')));
		o.cfgvalue = function() { const g = uci.sections('mosdns', 'dns_group').filter(function(g) { return g.is_default === '1'; })[0]; return g && g['.name']; };
		o.write = function(sid, value) { uci.sections('mosdns', 'dns_group').forEach(function(g) { uci.set('mosdns', g['.name'], 'is_default', g['.name'] === value ? '1' : '0'); }); };
		s = m.section(form.GridSection, 'dns_group', _('DNS groups'));
		s.sectiontitle = function(sid) { return uci.get('mosdns', sid, 'name') || _('Unnamed group'); };
		s.addremove = true;
		s.addbtntitle = _('Add DNS group');
		s.anonymous = true; // Hide the raw section ID input; keep a stable named section underneath.
		s.handleAdd = function(ev) {
			let id;
			do {
				id = 'dns_' + Array.from(crypto.getRandomValues(new Uint8Array(12)), b => b.toString(16).padStart(2, '0')).join('');
			} while (uci.get('mosdns', id));
			return form.GridSection.prototype.handleAdd.call(this, ev, id);
		};
		s.sortable = false;
		s.nodescriptions = true;
		s.handleRemove = function(sid, ev) {
			const refs = uci.sections('mosdns', 'rule').filter(function(r) { return r.dns_group === sid; });
			if (uci.get('mosdns', sid, 'is_default') === '1' || refs.length) {
				ui.addNotification(null, E('p', _('Choose another default and remove rule references before deleting this group.')), 'warning');
				return Promise.resolve();
			}
			return form.GridSection.prototype.handleRemove.call(this, sid, ev);
		};
		o = s.option(form.Value, 'name', _('Display name')); o.rmempty = false; o.modalonly = true;
		o = s.option(form.Flag, 'use_default_dns', _('Use interface DNS')); o.default = '0'; o.rmempty = false;
		o = s.option(form.DynamicList, 'dns', _('DNS servers'), _('One upstream per entry: IP, tls://, https://, h3:// or quic://.'));
		o.depends('use_default_dns', '0'); o.retain = true; o.rmempty = false; o.default = '8.8.8.8';
		o.textvalue = function(sid) {
			if (uci.get('mosdns', sid, 'use_default_dns') === '1')
				return E('span', {}, [interfaceDNSText]);
			return form.DynamicList.prototype.textvalue.call(this, sid);
		};
		o = s.option(form.DummyValue, '_interface_dns', _('DNS servers'));
		o.modalonly = true;
		o.default = interfaceDNSText;
		o.depends('use_default_dns', '1');
		o = s.option(form.Value, 'bootstrap_dns', _('Bootstrap DNS servers')); o.modalonly = true; o.datatype = 'ipaddr';
		o = s.option(form.Value, 'concurrent', _('Concurrency'), _('Leave empty to inherit the global setting.'));
		o.datatype = 'range(1,3)'; o.modalonly = true;
		return v2.render(m);
	}
});
