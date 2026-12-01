#!/bin/bash

set -ex

git config --global user.email "none@reply.com"
git config --global user.name "me dots"


pi --version

# Agent settings: pi-llama-cpp package plus the local llama.cpp servers.
mkdir -p ~/.pi/agent
cp -v /tmp/dev/settings.json ~/.pi/agent/settings.json
pi install npm:pi-llama-cpp

pi install npm:pi-token-speed
pi install npm:pi-web-access

mkdir -p ~/.pi/agent/extensions
cp -v /tmp/dev/finish.ts ~/.pi/agent/extensions/

echo "ok all done"
