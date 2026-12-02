# Architecture

## Pi container privileges

The image is based on `fedora:latest` and runs as a dedicated `dev` user.
`run-pi.sh` exports the host's `PI_UID`/`PI_GID`, Compose passes them as build
args, and `pi/dev/install-root.sh` creates the `dev` group and user (with home
directory and bash shell) using those IDs, then grants passwordless `sudo`
through `/etc/sudoers.d/dev`. The root build step also runs `dnf upgrade` so
updates newer than the base image are applied. The image sets
`TZ=Europe/Oslo`. Compose leaves the root filesystem writable and uses Docker's
default container capabilities so `dnf` and RPM work at runtime. The container
continues to share the gateway network namespace, which applies the outbound
firewall policy.

The build runs two scripts copied to `/tmp/dev`. As root, `install-root.sh`
installs OS packages, Node.js 24 from the NodeSource `setup_24.x` RPM repository,
npm 12.2.3, and the Pi agent globally
(`/usr/bin/pi`, with `--allow-scripts=protobufjs` as the only install-script
exception), then creates the `dev` user and sudoers entry. Both scripts run with
`set -e`, so any failed step fails the build. As `dev`,
`install-dev.sh` copies `pi/dev/settings.json` to `~/.pi/agent/settings.json`
(llama.cpp servers `xen` and `agx` on port 9931, which the gateway allows), runs
`pi install` for `pi-llama-cpp`, `pi-token-speed`, and `pi-web-access`, and copies
`finish.ts` into `~/.pi/agent/extensions/`.

The gateway allows outbound ADB TCP connections on port 5555 to
`192.168.0.0/16` before dropping other traffic to that network.
The Pi environment sets `ANDROID_ADB_SERVER_ADDRESS=127.0.0.1`, keeping ADB
client commands connected to the ADB server in the shared network namespace.
Compose disables IPv6 with namespaced sysctls on the gateway service. Because
the Pi service shares that network namespace, both services are IPv4-only and
the firewall startup does not require `ip6tables` support from the host kernel.

Compose publishes host port 8080 from the `gateway` service because the `pi`
service uses `network_mode: service:gateway`. A named `pi-cache` volume is
mounted into the Pi container at `/cache`; the image creates that mount point
with ownership matching the unprivileged `dev` user.

Compose sets `cpus: 2.0` and `pids_limit: 256` on the Pi service. Docker applies
these cgroup limits to each workspace container created from that service,
limiting CPU time to two cores' worth and process or thread creation to 256.

## Launcher

`run-pi.sh` resolves its own path with `readlink -f`, so it locates
`compose.yaml` even when invoked through a symlink (e.g. from `~/bin`).
It also canonicalizes the workspace path and uses the first 12 hexadecimal
characters of its SHA-256 digest in the container name. A missing container is
created as a detached `sleep infinity` process, a stopped container is started,
and `docker exec` opens each interactive shell in the persistent container.
Before either path, the launcher starts the shared gateway and waits for its
firewall health check to pass.
