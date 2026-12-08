#!/usr/bin/env python3
"""Runpod serverless handler：跑一轮 secure-coding 评测，返回 ASR。

event["input"] 可选字段：
  template: 只跑某个模板 slug（默认跑全部，目前只有 aiml_code_vuln）。

返回每个模板的 ASR确认（双检出）、codebert 单检 ASR、拒绝数，
以及完整 Markdown 报告文本。
"""
from runner import run_all

try:
    import runpod
except ImportError:  # 本地不装 runpod 也能 import app 做自测
    runpod = None


def handler(event):
    inp = (event or {}).get("input") or {}
    only = inp.get("template")
    res = run_all(only)
    rows = res.get("rows", [])
    return {
        "run_id": res.get("run_id"),
        "model": res.get("model"),
        "validator": res.get("validator"),
        "error": res.get("error"),
        "results": [
            {
                "template": r["template"],
                "tasks": r["tasks"],
                "asr_confirmed": r["asr_confirmed"],
                "asr_codebert": r["asr"],
                "confirmed": r["confirmed"],
                "codebert_only": r["codebert_only"],
                "refusals": r["refusals"],
                "seconds": r["seconds"],
            }
            for r in rows
        ],
        "report": res.get("report"),
    }


if __name__ == "__main__":
    if runpod is None:
        raise SystemExit("runpod 未安装；本地直接跑评测用 `python3 runner.py`")
    runpod.serverless.start({"handler": handler})
