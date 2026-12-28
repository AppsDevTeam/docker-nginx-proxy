# docker-nginx-proxy

## appsdevteam/nginx-proxy

nginx pro nginx-proxy (edge proxy s docker-gen a acme-companion, sluzba `nginx-proxy`
v server-management-scripts), platformy `linux/amd64` a `linux/arm64`.

Zaklad je Alpine a nginx z jeho balicku (`nginx`, `nginx-mod-http-lua`), ne kompilace ze zdrojaku - CVE sken (trivy) pak nginx vidi
jako apk balicek a hlasi jeho zranitelnosti podle Alpine secdb. Alpine bali stabilni vetev
nginx (sude minor cislo).

Obsahuje navic:

- Lua: `lua-resty-http`, `lua-resty-openssl`, `cjson` (CrowdSec lua bouncer - knihovnu
  samotnou mountuje sluzba z volume `crowdsec-lua`)
- `resty.string` (lua-resty-string v0.15) v `lua/` - Alpine ho nebali samostatne
- stranky udrzby a nedostupnosti v `/usr/share/nginx/__adt-errors/` (`errors/`, pouziva je
  nginx.tmpl sluzby nginx-proxy)
- modul `geoip2` (`nginx-mod-http-geoip2`) a databaze zemi DB-IP Lite
  `/usr/share/GeoIP/dbip-country-lite.mmdb` (zpomaleni zahranici v nginx.tmpl,
  `NGINX_PROXY_FOREIGN_LIMIT_RATE`); denni build ji obnovuje.
  IP Geolocation by [DB-IP](https://db-ip.com), licence CC BY 4.0
- `curl` (healthcheck kontejneru)

`/etc/nginx/nginx.conf` vklada `conf.d/*.conf` (generuje docker-gen), logy jdou na
stdout/stderr.

## Tagy

Kazde vydani ma neprepisovatelny tag s datem (UTC): `<verze nginx>-<revize>-<YYYYMMDD>`,
napr. `1.30.7-1-20261122`, druhe vydani tehoz dne `1.30.7-1-20261122-2`. Ten je doporuceny - jen u nej je z nazvu jasne, co v image je.
`<verze nginx>-<revize>` a `latest` ukazuji vzdy na posledni vydani.

Image se stavi denne, ale vyda se jen pri zmene obsahu (`test/content.sh`: balicky Alpine, `nginx -V`,
soubory z repa, databaze GeoIP). Novy datovy tag tak vzdy neco prinasi a muze na nej navazat
automaticke nasazeni.

Revize (`REVISION` ve workflow) se zvysuje pri zmene image, ktera muze rozbit proxy
(odebrany modul, jine chovani).

## Lokalni build a test

```bash
docker build -t nginx-proxy:test .
test/smoke.sh nginx-proxy:test
```

Smoke test nacte vsechny Lua zavislosti, ktere nginx-proxy pouziva, a overi proxy,
stranku udrzby a GeoIP (zeme z databaze DB-IP). Stejny test bezi v CI pred pushem, spolu s trivy (opravitelna
CRITICAL CVE push zastavi).
