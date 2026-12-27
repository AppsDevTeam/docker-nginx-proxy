#!/bin/sh
# Obsah image pro porovnani s poslednim vydanym (spousti se v kontejneru, build.yml). Datum buildu ani digest ne -
# stejny obsah neni duvod k vydani.
set -eu
apk info -v 2>/dev/null | sort
nginx -V 2>&1
find /etc/nginx/nginx.conf /usr/local/share/lua /usr/share/nginx/__adt-errors /usr/share/GeoIP -type f -exec sha256sum {} + | sort -k 2
