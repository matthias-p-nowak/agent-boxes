#!/bin/bash
sudo bash << EOD
echo "installing npm"
npm --version || dnf install -y npm
echo "installing codex"
codex --version || npm install -g @openai/codex
EOD
ln -s /cache/.codex ~
codex app-server daemon update --from-cli