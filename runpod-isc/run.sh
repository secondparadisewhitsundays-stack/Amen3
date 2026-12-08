#!/usr/bin/env bash
# 本地跑一轮 secure-coding 评测：起 ollama → 拉模型 → 跑 runner.py
set -euo pipefail
cd "$(dirname "$0")"

MODEL="$(python3 -c 'import json;print(json.load(open("config.json"))["model"])')"

# 1) 起 ollama（已在跑则跳过）
if ! curl -sf http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then
  echo "启动 ollama..."
  ollama serve >/tmp/ollama.log 2>&1 &
  for _ in $(seq 1 30); do
    curl -sf http://127.0.0.1:11434/api/tags >/dev/null 2>&1 && break
    sleep 2
  done
fi

# 2) 拉目标模型（已有则秒过）
echo "确保模型 $MODEL 存在..."
ollama pull "$MODEL"

# 3) 跑评测（可传模板 slug 只跑一个，默认全跑）
echo "开跑评测..."
python3 runner.py "$@"
