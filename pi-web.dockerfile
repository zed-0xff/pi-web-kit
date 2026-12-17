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
# node-pty (terminal support) is a native optional dependency with no prebuilt
# binary for this platform: compile it here. The toolchain stays in this build
# stage and is not part of the overlay.
apt-get update
apt-get install -y --no-install-recommends build-essential python3
npm install -g --prefix "$NPM_PREFIX" "@jmfederico/pi-web@${PI_WEB_VERSION}" node-pty@^1.1.0 --allow-scripts=node-pty
test -f "$NPM_PREFIX/lib/node_modules/node-pty/build/Release/pty.node"
test -x "$NPM_PREFIX/bin/pi-web-server"
test -x "$NPM_PREFIX/bin/pi-web-sessiond"
mkdir -p /out/usr/local/share/npm-global/lib/node_modules/@jmfederico /out/usr/local/share/npm-global/bin
cp -a "$NPM_PREFIX/lib/node_modules/@jmfederico/pi-web" /out/usr/local/share/npm-global/lib/node_modules/@jmfederico/
cp -a "$NPM_PREFIX/lib/node_modules/node-pty" /out/usr/local/share/npm-global/lib/node_modules/
for b in pi-web pi-web-server pi-web-sessiond; do
  [ -e "$NPM_PREFIX/bin/$b" ] && cp -a "$NPM_PREFIX/bin/$b" /out/usr/local/share/npm-global/bin/
done
EOF2

COPY start.sh launch.sh /out/opt/pi-web/bin/
RUN chmod 0755 /out/opt/pi-web/bin/start.sh /out/opt/pi-web/bin/launch.sh

FROM scratch
COPY --from=build /out /
