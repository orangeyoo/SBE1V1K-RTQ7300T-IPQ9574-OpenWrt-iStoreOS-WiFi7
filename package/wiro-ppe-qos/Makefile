include $(TOPDIR)/rules.mk

PKG_NAME:=wiro-ppe-qos
PKG_VERSION:=1.0
PKG_RELEASE:=1

include $(INCLUDE_DIR)/package.mk

define Package/wiro-ppe-qos
  SECTION:=net
  CATEGORY:=Network
  TITLE:=Wiro Qualcomm PPE Hardware QoS Netlink controller
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	$(CP) ./src/* $(PKG_BUILD_DIR)/
endef

define Build/Compile
	$(TARGET_CC) $(TARGET_CFLAGS) -Wall -Wextra -o $(PKG_BUILD_DIR)/wiro-ppe-qos $(PKG_BUILD_DIR)/wiro-ppe-qos.c
endef

define Package/wiro-ppe-qos/install
	$(INSTALL_DIR) $(1)/usr/sbin
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/wiro-ppe-qos $(1)/usr/sbin/wiro-ppe-qos
endef

$(eval $(call BuildPackage,wiro-ppe-qos))
