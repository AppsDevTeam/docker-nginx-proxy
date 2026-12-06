ARG ALPINE_VERSION=3.24
FROM alpine:${ALPINE_VERSION}

# nginx a moduly z balicku Alpine, ne kompilace ze zdrojaku: jen tak je trivy
# vidi jako apk balicky a porovnava s Alpine secdb (nginx zkompilovany do
# /usr/sbin byl pro CVE sken neviditelny - nginx2root, 11/2026).
RUN apk upgrade --no-cache \
    && apk add --no-cache \
        nginx \
        nginx-mod-http-lua \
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
# Stranky udrzby a nedostupnosti (nginx.tmpl v server-management-scripts, location /__adt-errors/)
COPY --chmod=0644 errors/ /usr/share/nginx/__adt-errors/
RUN chmod 0755 /usr/share/nginx/__adt-errors

EXPOSE 80 443
STOPSIGNAL SIGQUIT
CMD ["nginx", "-g", "daemon off;"]
