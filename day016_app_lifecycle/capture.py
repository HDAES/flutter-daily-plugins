"""Capture actual Chromium tab switching and verify Flutter lifecycle history."""
import argparse
import base64
import json
import select
import subprocess
import os
import sys
from pathlib import Path
import tempfile
import time
from playwright.sync_api import sync_playwright
from ci.capture_utils import code_card, encode_video

parser = argparse.ArgumentParser()
parser.add_argument("--url", required=True)
parser.add_argument("--out", required=True, type=Path)
args = parser.parse_args()
# Headless shell does not reliably hide background tabs. Use the full
# Chromium browser on the runner's virtual display for this demo only.
if sys.platform == "linux" and not os.environ.get("DISPLAY"):
    os.execvp("xvfb-run", ["xvfb-run", "-a", sys.executable, *sys.argv])

out = args.out.resolve()
out.mkdir(parents=True, exist_ok=True)
code = """late final AppLifecycleListener listener;

@override
void initState() {
  super.initState();
  listener = AppLifecycleListener(
    onStateChange: (state) {
      if (state == AppLifecycleState.resumed) {
        // Resume foreground work.
      } else {
        // Suspend nonessential work.
      }
    },
  );
}

@override
void dispose() {
  listener.dispose();
  super.dispose();
}"""


# Use Chromium's native debugging pipe for the two tabs. Playwright
# keeps its managed pages focused, which masks real visibility changes.
class Chrome:
    def __init__(self, process):
        self.process = process
        self.serial = 0
        self.buffer = b""

    def send(self, method, session=None, **params):
        self.serial += 1
        msg = dict(id=self.serial, method=method, params=params)
        if session:
            msg["sessionId"] = session
        self.process.stdin.write(json.dumps(msg).encode() + b"\0")
        self.process.stdin.flush()
        deadline = time.monotonic() + 25
        while True:
            while b"\0" not in self.buffer:
                left = deadline - time.monotonic()
                if left <= 0 or not select.select([self.process.stdout], [], [], left)[0]:
                    raise TimeoutError(method)
                block = os.read(self.process.stdout.fileno(), 65536)
                if not block:
                    raise RuntimeError("Chromium exited during " + method)
                self.buffer += block
            raw, self.buffer = self.buffer.split(b"\0", 1)
            response = json.loads(raw)
            if response.get("id") == self.serial:
                if "error" in response:
                    raise RuntimeError((method, response["error"]))
                return response["result"]

    def tab(self):
        target = self.send("Target.createTarget", url="about:blank")["targetId"]
        session = self.send("Target.attachToTarget", targetId=target, flatten=True)["sessionId"]
        self.send("Emulation.setDeviceMetricsOverride", session,
                  width=540, height=960, deviceScaleFactor=1, mobile=False)
        self.send("Target.activateTarget", targetId=target)
        return target, session

    def evaluate(self, session, expression):
        result = self.send("Runtime.evaluate", session, expression=expression,
                           returnByValue=True)
        if "exceptionDetails" in result:
            raise RuntimeError(result["exceptionDetails"])
        return result["result"].get("value")

    def screenshot(self, session, path):
        data = self.send("Page.captureScreenshot", session, format="png")
        path.write_bytes(base64.b64decode(data["data"]))


# Inspect the rendered Flutter semantics, including open shadow roots.
read_state = """(() => {
    const ids = [];
    function visit(root) {
        for (const el of root.querySelectorAll('*')) {
            const id = el.getAttribute('flt-semantics-identifier');
            if (id) ids.push(id);
            if (el.shadowRoot) visit(el.shadowRoot);
        }
    }
    visit(document);
    const count = prefix => Number(ids.find(id => id.startsWith(prefix))?.split('-').pop() ?? -1);
    return {hidden: document.hidden, focus: document.hasFocus(),
            active: ids.includes('state-resumed'), resume: count('resume-'),
            events: count('events-'), history: ids.filter(id => id.startsWith('history-'))};
})()"""


def wait_for_state(check, seconds=15):
    deadline = time.monotonic() + seconds
    while True:
        state = chrome.evaluate(app, read_state)
        if check(state):
            print("Observed:", state, flush=True)
            return state
        if time.monotonic() >= deadline:
            raise TimeoutError(f"Last browser and Flutter state: {state}")
        time.sleep(0.1)


def capture(session, seconds, name):
    global frame
    start = time.monotonic()
    for i in range(round(seconds * fps)):
        time.sleep(max(0, start + i / fps - time.monotonic()))
        path = frames / f"{frame:05d}.png"
        chrome.screenshot(session, path)
        if i == 0:
            (out / name).write_bytes(path.read_bytes())
        frame += 1


with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch()
    try:
        code_card(browser, title="App 生命周期监听", day="016", code=code, out=out / "code.png")
    finally:
        browser.close()

    # Chromium reads commands on fd 3 and replies on fd 4 (Linux CI).
    command = ["bash", "-c", 'exec 3<&0 4>&1; exec "$@" </dev/null >/dev/null',
               "chrome", p.chromium.executable_path, "--remote-debugging-pipe",
               "--user-data-dir=" + str(frames / "profile"), "--no-first-run",
               "--no-default-browser-check", "--disable-dev-shm-usage",
               "--no-sandbox", "--window-size=800,1100", "about:blank"]
    fps, frame = 12, 0
    with subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE) as proc:
        chrome = Chrome(proc)
        try:
            target, app = chrome.tab()
            chrome.send("Page.navigate", app, url=args.url)
            before = wait_for_state(lambda s: s["active"] and s["focus"]
                                    and s["resume"] >= 0 and s["events"] >= 0, 90)
            capture(app, 1.5, "initial.png")
            _, other = chrome.tab()
            chrome.evaluate(other, """document.body.innerHTML =
                '<main style="font:24px sans-serif;padding:42px;color:#172554">' +
                '<h2>Another browser tab</h2><p>The Flutter tab is in the background.</p>' +
                '<p>Switch back to see the recorded events.</p></main>'""")
            wait_for_state(lambda s: s["hidden"] or not s["focus"])
            capture(other, 1.5, "loading.png")
            chrome.send("Target.activateTarget", targetId=target)
            after = wait_for_state(lambda s: s["focus"] and not s["hidden"] and s["active"]
                                   and s["resume"] > before["resume"]
                                   and s["events"] >= before["events"] + 2)
            assert any(h.endswith(("-inactive", "-hidden")) for h in after["history"]), after
            capture(app, 3, "preview.png")
        finally:
            proc.terminate()
            try:
                proc.wait(timeout=5)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()
    encode_video(frames, out, fps)
    (out / "browser-test-report.txt").write_text(
        f"PASS: real Chromium tab switch. Before: {before}. After: {after}. "
        "Native paused/detached not verified.\n", encoding="utf-8")
