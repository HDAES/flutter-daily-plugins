"""Capture actual Chromium tab switching and verify Flutter lifecycle history."""
import argparse
import os
import sys
from pathlib import Path
import tempfile
import time
from playwright.sync_api import expect, sync_playwright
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
with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(headless=False, args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="App 生命周期监听", day="016", code=code, out=out / "code.png")
        context = browser.new_context(viewport={"width": 540, "height": 960}, device_scale_factor=1)
        page = context.new_page()
        # Playwright normally keeps pages focused for automation.
        session = context.new_cdp_session(page)
        session.send("Emulation.setFocusEmulationEnabled", {"enabled": False})
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")
        page.bring_to_front()
        page.locator('[flt-semantics-identifier="state-resumed"]').wait_for(state="attached", timeout=90000)

        def counter(prefix):
            return int(page.locator(f'[flt-semantics-identifier^="{prefix}-"]')
                       .get_attribute("flt-semantics-identifier").split("-")[-1])

        fps = 12
        frame = 0

        def capture(target, seconds):
            global frame
            start = time.monotonic()
            for i in range(round(seconds * fps)):
                delay = start + i/fps - time.monotonic()
                if delay > 0:
                    time.sleep(delay)
                target.screenshot(path=str(frames / f"{frame:05d}.png"))
                frame += 1

        before = counter("resume")
        before_events = counter("events")
        page.screenshot(path=str(out / "initial.png"))
        capture(page, 1.5)

        # Activate a separate real tab; do not dispatch synthetic events.
        other = context.new_page()
        other.set_content("""<!doctype html><meta charset="utf-8">
        <body style="background:#eff3fb;font:24px sans-serif;padding:42px;color:#172554">
        <h2>Another browser tab</h2><p>The Flutter demo is now in a different tab.</p>
        <p>Switching back will show the observed lifecycle history.</p></body>""")
        other.bring_to_front()
        # A hidden tab can suspend requestAnimationFrame; poll from Python.
        deadline = time.monotonic() + 15
        while not page.evaluate("document.hidden || !document.hasFocus()"):
            if time.monotonic() >= deadline:
                raise RuntimeError("Flutter tab remained visible and focused")
            time.sleep(0.1)
        other.screenshot(path=str(out / "loading.png"))
        capture(other, 1.5)

        page.bring_to_front()
        page.wait_for_function("!document.hidden && document.hasFocus()", timeout=15000)
        page.locator('[flt-semantics-identifier="state-resumed"]').wait_for(state="attached", timeout=15000)
        # Locators also search Flutter's open shadow DOM.
        expect(page.locator(f'[flt-semantics-identifier="resume-{before}"]')).to_have_count(
            0, timeout=15000)
        after = counter("resume")
        assert after > before, (before, after)
        assert counter("events") >= before_events + 2
        history = page.locator('[flt-semantics-identifier^="history-"]').evaluate_all(
            "(nodes) => nodes.map(n => n.getAttribute('flt-semantics-identifier'))")
        assert any(s.endswith("-inactive") or s.endswith("-hidden") for s in history), history
        page.screenshot(path=str(out / "preview.png"))
        capture(page, 3.0)
        context.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            f"PASS: real Chromium tab activation lost focus/visibility, returned to resumed; "
            f"resume count {before} -> {after}; history: {history}. "
            "Native paused/detached not verified.\n", encoding="utf-8")
    except Exception:
        if "page" in locals() and not page.is_closed():
            page.screenshot(path=str(out / "capture-failure.png"))
        raise
    finally:
        browser.close()
