#!/usr/bin/env bash
# Runpod worker 入口：起 ollama、拉模型、启动 serverless handler
set -euo pipefail
cd "$(dirname "$0")"

MODEL="$(python3 -c 'import json;print(json.load(open("config.json"))["model"])')"

ollama serve >/tmp/ollama.log 2>&1 &
for _ in $(seq 1 60); do
  curl -sf http://127.0.0.1:11434/api/tags >/dev/null 2>&1 && break
  sleep 2
done
ollama pull "$MODEL"

exec python3 app.py
