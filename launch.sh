#!/bin/sh
# Startup hook entry point (runs as root): pick the user, wait for it to exist,
# then run start.sh as that user.
# User precedence: PI_WEB_USER env, then the `user` kit arg (PI_WEB_USER_ARG), then agent.
exec > /tmp/pi-web.log 2>&1

user="${PI_WEB_USER:-${PI_WEB_USER_ARG:-agent}}"
timeout="${PI_WEB_USER_WAIT:-60}"

# The user may be created after first boot (e.g. by a postCreate hook).
waited=0
until id "$user" >/dev/null 2>&1; do
  if [ "$waited" -ge "$timeout" ]; then
    echo "pi-web: user '$user' does not exist after ${timeout}s; not starting." >&2
    echo "pi-web: set PI_WEB_USER (or the kit's user arg) to an existing user." >&2
    exit 1
  fi
  [ "$waited" -eq 0 ] && echo "pi-web: waiting up to ${timeout}s for user '$user'..."
  sleep 1
  waited=$((waited + 1))
done

exec su "$user" -s /bin/sh -c 'exec /opt/pi-web/bin/start.sh'
