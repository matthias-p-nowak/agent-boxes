#!/bin/bash
set -eu

# Match the container's dev account and workspace to this caller.
export PI_UID="$(id -u)"
export PI_GID="$(id -g)"
export PI_WORKSPACE="$(readlink -f -- "${PI_WORKSPACE:-$PWD}")"

# Resolve symlinks so the script also works when linked from e.g. ~/bin.
script_dir="$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")"
compose_file="${script_dir}/compose.yaml"

# Watch the Compose-managed service or run a disposable interactive container.
mode="default"
case "${1:-}" in
    --watch)
        [ "$#" -eq 1 ] || {
            printf 'Usage: %s [--watch]\n' "$0" >&2
            exit 2
        }
        mode="watch"
        ;;
    "")
        ;;
    *)
        printf 'Usage: %s [--watch]\n' "$0" >&2
        exit 2
        ;;
esac

# Allow local containers to connect to the host X server.
xhost +local:

if [ "${mode}" = "watch" ]; then
    exec docker compose -f "${compose_file}" watch pi
fi

# Run an interactive disposable Pi container. Compose starts the gateway and
# waits for its health check through the Pi service's depends_on condition.
run_status=0
docker compose -f "${compose_file}" run --rm pi || run_status=$?
reset
clear
exit "${run_status}"
