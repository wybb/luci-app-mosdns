# SPDX-License-Identifier: GPL-3.0-only

include $(TOPDIR)/rules.mk

PKG_NAME:=v2ray-geodata
PKG_RELEASE:=1

include $(INCLUDE_DIR)/package.mk

GEOIP_VERSION:=202612030025
GEOIP_FILE:=loyalsoldier-geoip-only-cn-private.dat.$(GEOIP_VERSION)
define Download/geoip
  URL:=https://github.com/Loyalsoldier/geoip/releases/download/$(GEOIP_VERSION)/
  URL_FILE:=geoip-only-cn-private.dat
  FILE:=$(GEOIP_FILE)
  HASH:=c4f471822b8d3e94f9bcbaa48fea555850c032d0374592dbfa54b9af83a19489
endef

GEOSITE_VERSION:=202612052203
GEOSITE_FILE:=loyalsoldier-geosite.dat.$(GEOSITE_VERSION)
define Download/geosite
  URL:=https://github.com/Loyalsoldier/v2ray-rules-dat/releases/download/$(GEOSITE_VERSION)/
  URL_FILE:=geosite.dat
  FILE:=$(GEOSITE_FILE)
  HASH:=e4be235ddc3c87ba8dae362a54dc0c2e6e95ed219387d7563b8140c33f6e1b21
endef

define Package/v2ray-geodata/default
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=IP Addresses and Names
  PKGARCH:=all
endef

define Package/v2ray-geoip
  $(call Package/v2ray-geodata/default)
  TITLE:=GeoIP List for V2Ray (China and private networks)
  URL:=https://github.com/Loyalsoldier/geoip
  VERSION:=$(GEOIP_VERSION)-r$(PKG_RELEASE)
  LICENSE:=CC-BY-SA-4.0
endef

define Package/v2ray-geosite
  $(call Package/v2ray-geodata/default)
  TITLE:=GeoSite List for V2Ray
  URL:=https://github.com/Loyalsoldier/v2ray-rules-dat
  VERSION:=$(GEOSITE_VERSION)-r$(PKG_RELEASE)
  LICENSE:=GPL-3.0
endef

define Build/Prepare
	$(call Build/Prepare/Default)
ifneq ($(CONFIG_PACKAGE_v2ray-geoip),)
	$(call Download,geoip)
endif
ifneq ($(CONFIG_PACKAGE_v2ray-geosite),)
	$(call Download,geosite)
endif
endef

define Build/Compile
endef

define Package/v2ray-geoip/install
	$(INSTALL_DIR) $(1)/usr/share/v2ray
	$(INSTALL_DATA) $(DL_DIR)/$(GEOIP_FILE) $(1)/usr/share/v2ray/geoip.dat
endef

define Package/v2ray-geosite/install
	$(INSTALL_DIR) $(1)/usr/share/v2ray
	$(INSTALL_DATA) $(DL_DIR)/$(GEOSITE_FILE) $(1)/usr/share/v2ray/geosite.dat
endef

$(eval $(call BuildPackage,v2ray-geoip))
$(eval $(call BuildPackage,v2ray-geosite))
