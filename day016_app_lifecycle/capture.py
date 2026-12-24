"""Capture actual Chromium tab switching and verify Flutter lifecycle history."""
import argparse
from pathlib import Path
import tempfile
import time
from playwright.sync_api import sync_playwright
from ci.capture_utils import code_card, encode_video

parser = argparse.ArgumentParser()
parser.add_argument("--url", required=True)
parser.add_argument("--out", required=True, type=Path)
args = parser.parse_args()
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
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="App 生命周期监听", day="016", code=code, out=out / "code.png")
        context = browser.new_context(viewport={"width": 540, "height": 960}, device_scale_factor=1)
        page = context.new_page()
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
        page.wait_for_function("document.hidden || !document.hasFocus()", timeout=15000)
        other.screenshot(path=str(out / "loading.png"))
        capture(other, 1.5)

        page.bring_to_front()
        page.wait_for_function("!document.hidden && document.hasFocus()", timeout=15000)
        page.locator('[flt-semantics-identifier="state-resumed"]').wait_for(state="attached", timeout=15000)
        page.wait_for_function(
            """before => [...document.querySelectorAll('[flt-semantics-identifier^="resume-"]')]
            .some(el => Number(el.getAttribute('flt-semantics-identifier').split('-').pop()) > before)""",
            arg=before, timeout=15000)
        after = counter("resume")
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
