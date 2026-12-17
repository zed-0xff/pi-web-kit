# pi-web

Runs [PI WEB](https://pi-web.dev) (`@jmfederico/pi-web`) in a Docker sandbox,
listening on container port 8504. It is a **mixin**: layer it onto the `pi`
sandbox so PI WEB finds `pi` on PATH and uses its credentials.

```console
sbx run --kit ./pi-web pi /path/to/workspace
sbx ports <sandbox>        # find the host port mapped to 8504
```

Then open `http://localhost:<host-port>`. Logs: `/tmp/pi-web.log` in the sandbox.

Built on the `pi` image, so it reuses its Node and Pi install (verified: serves HTTP 200 on 8504, terminal plugin healthy).

Needs an `sbx` release candidate/nightly (kit format v3). Build check:
`docker buildx build ./pi-web`. PI WEB has no authentication; do not expose the
host port beyond localhost. Pin the version with the `version` arg.
