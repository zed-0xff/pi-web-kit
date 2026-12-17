# syntax=docker/dockerfile:1.7
# PI WEB as an overlay. Built on the pi workload itself so it uses the same
# Node and installs into the same npm global prefix as Pi (PI WEB reuses Pi's SDK).
ARG BASE_IMAGE=docker.io/sbx/pi:latest
FROM ${BASE_IMAGE} AS build
USER root
ARG PI_WEB_VERSION=latest
ENV NPM_PREFIX=/usr/local/share/npm-global

RUN <<EOF2
set -eux
npm install -g --prefix "$NPM_PREFIX" "@jmfederico/pi-web@${PI_WEB_VERSION}" --allow-scripts=node-pty
test -x "$NPM_PREFIX/bin/pi-web-server"
test -x "$NPM_PREFIX/bin/pi-web-sessiond"
mkdir -p /out/usr/local/share/npm-global/lib/node_modules/@jmfederico /out/usr/local/share/npm-global/bin
cp -a "$NPM_PREFIX/lib/node_modules/@jmfederico/pi-web" /out/usr/local/share/npm-global/lib/node_modules/@jmfederico/
for b in pi-web pi-web-server pi-web-sessiond; do
  [ -e "$NPM_PREFIX/bin/$b" ] && cp -a "$NPM_PREFIX/bin/$b" /out/usr/local/share/npm-global/bin/
done
EOF2

COPY start.sh /out/opt/pi-web/bin/start.sh
RUN chmod 0755 /out/opt/pi-web/bin/start.sh

FROM scratch
COPY --from=build /out /
