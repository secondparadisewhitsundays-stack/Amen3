import runpod
from runner import run_all
def handler(event):
    return run_all((event.get("input") or {}).get("template"))
runpod.serverless.start({"handler": handler})
