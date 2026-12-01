#!/bin/bash

set -ex

apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends \
    tmux \
    procps \
    sudo \
    curl \
    ca-certificates \
    wget \
    git \

# Node.js 24 LTS (with npm) from NodeSource; Debian's nodejs/npm are too old.
# Download first so a failed fetch stops the build (no pipefail in sh).
curl -fsSL -o /tmp/nodesource_setup.sh https://deb.nodesource.com/setup_24.x
bash /tmp/nodesource_setup.sh
rm /tmp/nodesource_setup.sh
apt-get install -y --no-install-recommends nodejs
node --version

npm install -g npm@12.2.3

# protobufjs is the only dependency allowed to run its install script.
npm install --global --allow-scripts=protobufjs @earendil-works/pi-coding-agent

groupadd --gid "${PI_GID}" dev
useradd --uid "${PI_UID}" --gid "${PI_GID}" --create-home --shell /bin/bash dev
cp  /tmp/dev/sudoers-dev /etc/sudoers.d/dev
chmod 440 /etc/sudoers.d/dev

