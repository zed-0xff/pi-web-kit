#!/bin/sh
# Starts PI WEB's two processes; the server stays in the foreground.
export PATH="/usr/local/share/npm-global/bin:$PATH"
export PI_WEB_HOST=0.0.0.0
export PI_WEB_PORT=8504
# Sandbox-published port: reached via localhost on the host, but the Host
# header may differ; the sandbox boundary is the access control here.
export PI_WEB_HOST_ACCESS='{"mode":"any"}'
cd "${WORKSPACE_DIR:-$HOME}" || cd "$HOME"
pi-web-sessiond &
exec pi-web-server
