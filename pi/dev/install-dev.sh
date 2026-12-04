#!/bin/bash

set -x

sudo /tmp/dev/install-root.sh

git config --global user.email "none@reply.com"
git config --global user.name "me dots"

# pi --version

# Agent settings: pi-llama-cpp package plus the local llama.cpp servers.
mkdir -pv ~/.pi/agent/extensions
cp -v /tmp/dev/{auth,settings}.json  ~/.pi/agent/
chmod go= ~/.pi/agent/auth.json

# pi install npm:pi-llama-cpp
# pi install npm:pi-token-speed
# pi install npm:pi-web-access

cp -v /tmp/dev/finish.ts ~/.pi/agent/extensions/

echo "ok all done"

# Run an explicit container command, or open the normal interactive shell.
if [ "$#" -gt 0 ]; then
    exec "$@"
fi

exec bash -l
