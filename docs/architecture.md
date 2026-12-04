# Architecture

## Pi container privileges

The image is based on `fedora:latest` and runs as a dedicated `dev` user.
`run-pi.sh` exports the host's `PI_UID`/`PI_GID`, Compose passes them as build
args, and the Dockerfile creates the `dev` group and user (with home directory
and bash shell) using those IDs. The image installs the bootstrap packages
`sudo` and `shadow-utils`, plus `tmux`, `procps-ng`, `curl`, CA certificates,
`wget`, and `git`, then grants passwordless `sudo` through
`/etc/sudoers.d/dev`. It sets `TZ=Europe/Oslo` and
`NPM_CONFIG_CACHE=/cache/npm-dev`. Compose leaves the root filesystem writable
and uses Docker's default container capabilities so `dnf` and RPM work at
runtime. The container continues to share the gateway network namespace, which
applies the outbound firewall policy.

The image entrypoint is `/tmp/dev/install-dev.sh`, running as `dev`. It first
uses `sudo` to run `install-root.sh`, which upgrades Fedora, installs the normal
OS packages plus Fedora's `nodejs` and `nodejs-npm`, and installs the Pi agent
globally (`/usr/bin/pi`, with `--allow-scripts=protobufjs` as the only
install-script exception). The entrypoint then copies the embedded `auth.json`
and `settings.json` to `~/.pi/agent/`, restricts the authentication file to the
user, installs `pi-llama-cpp`, `pi-token-speed`, and `pi-web-access`, and copies
`finish.ts` into `~/.pi/agent/extensions/`. Finally, it executes an explicit
container command when provided or opens `bash -l`. Both scripts use `set -e`,
so setup failures prevent the requested command or shell from starting.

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
with ownership matching the unprivileged `dev` user. A separate `dnf-cache`
volume is mounted at DNF5's root cache path, `/var/cache/libdnf5`, and the startup
script appends `keepcache=True` to
`/etc/dnf/dnf.conf` so downloaded RPMs remain available across disposable Pi
containers. Before upgrading, `install-root.sh` runs `dnf check-upgrade
--refresh`: status 0 skips the transaction, status 100 runs `dnf upgrade`, and
other statuses fail setup. The `pi-cache` volume also holds `/cache/npm-root`
for the root global Pi install and `/cache/npm-dev` for extension installs; the
separate directories prevent root-owned npm metadata from blocking `dev`. The
Dockerfile-level npm cache environment variable is inherited by the entrypoint,
Pi, and npm subprocesses after the volume is mounted.

Compose sets `cpus: 2.0` and `pids_limit: 256` on the Pi service. Docker applies
these cgroup limits to each workspace container created from that service,
limiting CPU time to two cores' worth and process or thread creation to 256.

The Pi service defines a Compose `develop.watch` rule for the `pi/` build
context with the `rebuild` action. `run-pi.sh --watch` executes
`docker compose watch pi`, which starts the Compose service and rebuilds and
recreates it after image-source changes. The foreground watcher is separate
from the disposable container used when the launcher is invoked without
arguments; a second terminal can enter the watched service with
`docker compose exec pi bash -l`.

## Launcher

`run-pi.sh` resolves its own path with `readlink -f`, so it locates
`compose.yaml` even when invoked through a symlink (e.g. from `~/bin`).
It canonicalizes the workspace path and runs `docker compose run --rm pi` to
open an interactive disposable container. Compose uses the Pi service's
`depends_on` condition to start the shared gateway and wait for its health
check. Exiting the shell removes that Pi container while leaving the gateway
running. The launcher restores the terminal and returns the container command's
exit status.
