#!/bin/bash

set -ex

dnf upgrade --refresh -y
dnf install -y --setopt=install_weak_deps=False \
    tmux \
    procps-ng \
    sudo \
    curl \
    ca-certificates \
    wget \
    git \
    shadow-utils

# Node.js 24 LTS (with npm) from NodeSource; keep it independent of Fedora.
# Download first so a failed fetch stops the build (no pipefail in sh).
curl -fsSL -o /tmp/nodesource_setup.sh https://rpm.nodesource.com/setup_24.x
bash /tmp/nodesource_setup.sh
rm /tmp/nodesource_setup.sh
dnf install -y --setopt=install_weak_deps=False nodejs
dnf clean all
node --version

npm install -g npm@12.2.3

# protobufjs is the only dependency allowed to run its install script.
npm install --global --allow-scripts=protobufjs @earendil-works/pi-coding-agent

groupadd --gid "${PI_GID}" dev
useradd --uid "${PI_UID}" --gid "${PI_GID}" --create-home --shell /bin/bash dev
cp  /tmp/dev/sudoers-dev /etc/sudoers.d/dev
chmod 440 /etc/sudoers.d/dev

