#!/bin/bash
# Send text from stdin to owner via WeChat iLink proactive push.
set -e
export ILINK_DATA_DIR="$HOME/workspace/wechat-bridge/data"
OWNER=$(python3 -c "import json; d=json.load(open('$HOME/workspace/wechat-bridge/data/owner.json')); print(d['owner_ids'][0])")
exec "$HOME/workspace/wechat-bridge/venv/bin/python3" "$HOME/workspace/wechat-bridge/repo/ilink.py" proactive "$OWNER" -
