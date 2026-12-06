ARG ALPINE_VERSION=3.24
FROM alpine:${ALPINE_VERSION}

# nginx a moduly z balicku Alpine, ne kompilace ze zdrojaku: jen tak je trivy
# vidi jako apk balicky a porovnava s Alpine secdb (nginx zkompilovany do
# /usr/sbin byl pro CVE sken neviditelny - nginx2root, 11/2026).
RUN apk upgrade --no-cache \
    && apk add --no-cache \
        nginx \
        nginx-mod-http-lua \
        nginx-mod-http-geoip2 \
        lua-resty-http \
        lua-resty-openssl \
        lua5.1-cjson \
        curl \
    && ln -sf /dev/stdout /var/log/nginx/access.log \
    && ln -sf /dev/stderr /var/log/nginx/error.log \
    && mkdir -p /etc/nginx/conf.d /usr/share/nginx/html

# lua-resty-string v0.15 (CrowdSec bouncer) - Alpine ho bali jen se zavislosti na celem openresty
COPY lua/ /usr/local/share/lua/5.1/
COPY nginx.conf /etc/nginx/nginx.conf
# Zeme klienta pro zpomaleni zahranici (geoip2 v nginx.tmpl, FOREIGN_LIMIT_RATE).
# DB-IP Lite je CC BY 4.0 (smi se pribalit, GeoLite2 ne); tydenni rebuild ji obnovuje.
# Na zacatku mesice novy soubor jeste nemusi byt - pak predchozi mesic.
RUN mkdir -p /usr/share/GeoIP \
    && for m in "$(date -u +%Y-%m)" "$(date -u -d "@$(( $(date +%s) - 2678400 ))" +%Y-%m)"; do \
        curl -fsSL "https://download.db-ip.com/free/dbip-country-lite-$m.mmdb.gz" | gunzip > /usr/share/GeoIP/dbip-country-lite.mmdb \
        && [ -s /usr/share/GeoIP/dbip-country-lite.mmdb ] && break; \
    done \
    && [ -s /usr/share/GeoIP/dbip-country-lite.mmdb ]
LABEL org.opencontainers.image.description="nginx-proxy Apps Dev Team; IP Geolocation by DB-IP (https://db-ip.com), CC BY 4.0"
# Stranky udrzby a nedostupnosti (nginx.tmpl v server-management-scripts, location /__adt-errors/)
COPY --chmod=0644 errors/ /usr/share/nginx/__adt-errors/
RUN chmod 0755 /usr/share/nginx/__adt-errors

EXPOSE 80 443
STOPSIGNAL SIGQUIT
CMD ["nginx", "-g", "daemon off;"]
