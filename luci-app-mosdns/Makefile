include $(TOPDIR)/rules.mk

PKG_NAME:=luci-app-mosdns
PKG_VERSION:=1.7.14
PKG_RELEASE:=3

LUCI_TITLE:=LuCI Support for mosdns
LUCI_PKGARCH:=all
LUCI_DEPENDS:=+mosdns +bind-dig +flock +coreutils-timeout +uclient-fetch +v2ray-geoip +v2ray-geosite +geo2txt +ucode +ucode-mod-fs +ucode-mod-uci +ucode-mod-ubus

PKG_MAINTAINER:=sbwml <admin@cooluc.com>

define Package/$(PKG_NAME)/conffiles
/etc/config/mosdns
/etc/mosdns/cache.dump
/etc/mosdns/config_custom.yaml
/etc/mosdns/rule
/etc/mosdns/stats.dump
/etc/mosdns/config.fingerprint
/etc/mosdns/dnsmasq-backup.json
endef

include $(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt buildroot signature
