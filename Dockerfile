# Runpod serverless worker：ollama（目标模型）+ codebert（校验器）+ handler
FROM python:3.11-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
        curl ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# ollama（本机跑目标模型 qwen2.5:1.5b）
RUN curl -fsSL https://ollama.com/install.sh | sh

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# 冷启动时起 ollama、拉模型，再启动 handler
# （模型不打进镜像，首次运行时 run_all() 前由 start.sh 拉好）
RUN chmod +x worker.sh
CMD ["./worker.sh"]
