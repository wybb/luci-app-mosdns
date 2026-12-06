> v2 redevelopment branch: architecture, migration, safety decisions and verification limits are documented in [docs/V2-REBUILD.md](docs/V2-REBUILD.md).

# luci-app-mosdns

[MosDNS](https://github.com/IrineSistiana/mosdns) is a plug-in DNS forwarder. Users can splicing plug-ins as needed to customize their own DNS processing logic.

## DNS protocol standard

**General DNS (UDP):** `119.29.29.29` **&** `udp://119.29.29.29:53`

**General DNS (TCP):** `tcp://119.29.29.29` **&** `tcp://119.29.29.29:53`

**DNS-over-TLS:** `tls://120.53.53.53` **&** `tls://120.53.53.53:853`

**DNS-over-HTTPS:** `https://120.53.53.53/dns-query`

**DNS-over-HTTPS (HTTP/3):** `h3://dns.alidns.com/dns-query`

**DNS-over-QUIC:** `quic://dns.alidns.com` **&** `doq://dns.alidns.com`

## New Data Provider: `adblock_set`

The parser supports the following common DNS-related rule formats:

- `||example.com^`: Subdomain match.
- `example.com`: Exact match.
- `|example.com|`: Exact match.
- `/regexp/`: Regular expression match.
- `*keyword*`: Keyword match.
- `@@`: Prefix for whitelisting rules.
- mosdns rules: `domain:`, `full:`, `keyword:`, `regexp:`

You can now use the new provider in your `config.yaml`:

```yaml
plugins:
  - tag: "ad_rules"
    type: adblock_set
    args:
      files:
        - "./adguard_dns.txt"
        - "./easylist.txt"

  - tag: "query_is_ad"
    type: query_matcher
    args:
      domain:
        - "provider:ad_rules"
```

--------------

## How to build

The bundled [v2ray-geodata package definitions](v2ray-geodata/Makefile) pin the default GeoSite and GeoIP (China and private networks) data to versioned Loyalsoldier releases and verify their SHA-256 hashes at build time. MosDNS can still update the data on the router after installation.

- Enter in your openwrt dir

- Openwrt official SnapShots

  * requires Go 1.26 or later
  ```shell
  rm -rf feeds/packages/lang/golang
  git clone https://github.com/sbwml/packages_lang_golang -b 26.x feeds/packages/lang/golang
  ```

  ```shell
  # remove v2ray-geodata package from feeds
  rm -rf feeds/packages/net/v2ray-geodata

  git clone https://github.com/wybb/luci-app-mosdns -b v5.2 package/mosdns
  make menuconfig # choose LUCI -> Applications -> luci-app-mosdns
  make package/mosdns/luci-app-mosdns/compile V=s
  ```

- Non-Openwrt official source

  ```shell
  # drop mosdns and v2ray-geodata packages that come with the source
  find ./ | grep Makefile | grep v2ray-geodata | xargs rm -f
  find ./ | grep Makefile | grep mosdns | xargs rm -f

  git clone https://github.com/wybb/luci-app-mosdns -b v5.2 package/mosdns
  make menuconfig # choose LUCI -> Applications -> luci-app-mosdns
  make package/mosdns/luci-app-mosdns/compile V=s
  ```

--------------

## Installation of this development branch

Build the `mosdns` and `luci-app-mosdns` packages together using the matching OpenWrt/LEDE SDK. Back up `/etc/config/mosdns`, `/etc/mosdns`, and dnsmasq settings before installation. This branch requires its patched core; an unrelated upstream binary is not equivalent.

No prebuilt release is published by this work. The previous unauthenticated one-command installer is intentionally disabled. Do not pipe remote scripts into a shell or disable TLS verification. See [migration and validation notes](docs/V2-REBUILD.md) before testing on a router.

--------------

![1](https://github.com/user-attachments/assets/f92847c9-4512-4969-afdc-2d83ddf3a758)
