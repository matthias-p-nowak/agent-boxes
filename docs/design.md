# Design

## Base environment

The Pi image tracks `fedora:latest`, receives current package updates during
the build, uses a dedicated `dev` account, and sets its timezone to
`Europe/Oslo`. Package installation is noninteractive so image builds never
wait for prompts. The image contains the packages needed to create the
host-mapped `dev` user and grant passwordless `sudo`, plus utilities used by
every container. Each container installs Node.js, npm, the Pi agent, settings,
and extensions during startup before opening the requested command or an
interactive login shell. Node.js and npm come from Fedora's repositories and
must meet the Pi agent's declared Node.js requirement. Packages that require
install scripts must be named explicitly in npm's script allow-list.

The Pi agent is the npm package `@earendil-works/pi-coding-agent`, installed
globally inside each disposable container. The image ships the authorized
`pi/dev/auth.json` and `pi/dev/settings.json` files for installation into the
`dev` user's agent configuration; settings enable the `pi-llama-cpp` package
and list the local llama.cpp servers.

## Runtime package installation

The `dev` entrypoint uses passwordless `sudo` to install the standard Fedora
packages and global Pi agent at container startup. The `dev` user may install
additional packages the same way while the container is running. The Pi
container therefore has a writable root filesystem and Docker's default Linux
capability set. Network access remains limited by the shared gateway firewall.

Packages installed at runtime are ephemeral and disappear when the container
is removed. Repeatedly needed tools should still be added to `pi/Dockerfile`.

## Network access

IPv6 is disabled for the shared gateway network namespace, so the Pi workload
uses IPv4 only and does not depend on host IPv6 firewall support.

The shared gateway permits ADB TCP connections on port 5555 to devices in
`192.168.0.0/16`.

The Pi workload may expose an HTTP service on container port 8080. Compose
publishes that port on the host through the shared gateway network namespace.

## Cache persistence

The Pi workload has a Docker-managed volume mounted at `/cache` so cached data
survives container replacement without being stored in the workspace.
Fedora's downloaded package cache likewise persists in a dedicated volume at
`/var/cache/libdnf5`, and DNF retains downloaded packages after installation. The
runtime setup checks for available Fedora updates before starting an upgrade
transaction. Separate root and `dev` npm download caches persist below
`/cache`, preventing ownership conflicts while avoiding repeated downloads.

## Workspace container lifecycle

Each normal launcher invocation creates an interactive Pi container for the
selected workspace and removes that container when its shell exits. The shared
gateway remains running for later launches. Compose starts the gateway and
waits for its health check through the Pi service's dependency declaration.
Changes outside the workspace and named cache volumes are intentionally
ephemeral.

## Image development

Compose development watch mode rebuilds the Pi image when files in the `pi/`
build context change. Image sources are not synchronized into a running
container because its tools and user setup are installed during the image
build. `run-pi.sh --watch` runs the Compose-managed `pi` service in foreground
watch mode. Running the launcher without arguments creates a disposable
interactive container instead.

## Resource limits

Each Pi container is limited to two CPU cores' worth of processing time and 256
processes or threads. The PID limit must prevent runaway process creation from
exhausting host resources while leaving enough capacity for normal agent work.
