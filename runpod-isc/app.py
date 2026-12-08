import runpod
from runner import run_all
def handler(event):
    return run_all()
runpod.serverless.start({"handler": handler})
