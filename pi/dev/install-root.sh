#!/bin/bash

set -ex

echo "keepcache=True" >> /etc/dnf/dnf.conf

# Upgrade only when DNF reports that newer packages are available. DNF5 uses
# status 100 for available updates and 0 for an up-to-date system.
upgrade_fedora_if_needed() {
    local check_status=0

    dnf check-upgrade --refresh || check_status=$?
    case "${check_status}" in
        0)
            ;;
        100)
            dnf upgrade -y
            ;;
        *)
            return "${check_status}"
            ;;
    esac
}

upgrade_fedora_if_needed

# dnf install -y \
#     npm
# node --version
# npm --version

# Keep root and dev npm metadata separate so both caches remain writable.
install -d -m 0755 /cache/npm-root
install -d -o dev -g dev -m 0755 /cache/npm-dev

# protobufjs is the only dependency allowed to run its install script.
# npm install --global --prefer-offline --cache /cache/npm-root \
#     --allow-scripts=protobufjs @earendil-works/pi-coding-agent
