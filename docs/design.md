# Design

## Base environment

The Pi image uses the current Debian stable release (trixie), so the base
receives security updates, and a dedicated `dev` account, sets its
timezone to `Europe/Oslo`, and performs package installation noninteractively
so image builds never wait for prompts. Node.js and npm are pinned independently
of Debian's package repositories to keep JavaScript tooling reproducible.
Operating-system packages, npm itself, coding agents, and Pi extensions install
in separate build steps with version checks. Packages that require install
scripts must be named explicitly in npm's script allow-list.

The Pi agent is the npm package `@earendil-works/pi-coding-agent`, installed
globally. The image ships `pi/dev/settings.json` as the `dev` user's agent
settings; it enables the `pi-llama-cpp` package and lists the local llama.cpp
servers.

## Runtime package installation

The `dev` user may install Debian packages while the container is running by
using passwordless `sudo`. The Pi container therefore has a writable root
filesystem and Docker's default Linux capability set. Network access remains
limited by the shared gateway firewall.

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

## Workspace container lifecycle

Each canonical workspace path has one stable Pi container. Running the launcher
again for that workspace reuses the running container or restarts it when
stopped; a different workspace path selects a different container. Containers
remain until explicitly removed so runtime package installations persist.

## Resource limits

Each Pi container is limited to two CPU cores' worth of processing time and 256
processes or threads. The PID limit must prevent runaway process creation from
exhausting host resources while leaving enough capacity for normal agent work.
