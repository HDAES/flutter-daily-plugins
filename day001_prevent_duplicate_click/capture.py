"""Exercise the real compiled Day 001 app and capture its rendered frames."""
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
source = (Path(__file__).parent / "lib/async_action_button.dart").read_text(encoding="utf-8")
# Extract the real guard and cleanup method, not a separately maintained snippet.
start = source.index("  Future<void> _handlePressed()")
end = source.index("\n  @override", start)
code = "\n".join(line[2:] if line.startswith("  ") else line
                 for line in source[start:end].strip("\n").splitlines())

with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="防止按钮重复点击", day="001", code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width":540,"height":960}, device_scale_factor=1)
        page.set_default_timeout(20000)
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")
        def count(n):
            return page.locator(f'[flt-semantics-identifier="request-count-{n}"]')
        button = page.locator('[flt-semantics-identifier="submit-button"]')
        count(0).wait_for(state="attached", timeout=90000)
        button.wait_for(state="attached")
        page.wait_for_timeout(800)
        box = button.bounding_box()
        if box is None or box["width"] <= 0 or box["height"] <= 0:
            raise RuntimeError("Could not locate the real Flutter button")
        x = box["x"] + box["width"] / 2
        y = box["y"] + box["height"] / 2
        page.screenshot(path=str(out / "initial.png"))
        # A visible pointer ring indicates actual injected mouse clicks in the recording.
        page.evaluate("""() => {
          const ring = document.createElement('div');
          ring.style.cssText = 'position:fixed;width:36px;height:36px;border:3px solid #1e88e5;border-radius:50%;pointer-events:none;z-index:2147483647;transform:translate(-50%,-50%);display:none';
          document.body.appendChild(ring);
          window.addEventListener('pointerdown', e => {
            ring.style.left = e.clientX + 'px'; ring.style.top = e.clientY + 'px';
            ring.style.display = 'block';
            clearTimeout(ring._timer);
            ring._timer = setTimeout(() => ring.style.display = 'none', 250);
          }, true);
        }""")
        fps = 12
        begin = time.monotonic()
        clicks = 0
        loading_captured = False
        for frame in range(72):
            target = begin + frame / fps
            delay = target - time.monotonic()
            if delay > 0:
                time.sleep(delay)
            # Seven actual mouse clicks within the first request's two-second window.
            if 12 <= frame <= 24 and frame % 2 == 0:
                page.mouse.click(x, y)
                clicks += 1
            if frame == 26:
                count(1).wait_for(state="attached", timeout=1000)
                if count(2).count():
                    raise AssertionError("Duplicate submission detected")
                page.screenshot(path=str(out / "loading.png"))
                loading_captured = True
            page.screenshot(path=str(frames / f"{frame:05d}.png"), timeout=10000)
        if clicks != 7 or not loading_captured:
            raise AssertionError("Capture sequence did not complete")
        count(1).wait_for(state="attached")
        page.screenshot(path=str(out / "preview.png"))
        # Confirm the lock releases after completion, without adding a second request to the GIF.
        page.mouse.click(x, y)
        count(2).wait_for(state="attached", timeout=3000)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Seven rapid clicks caused exactly one request; "
            "after completion, another click caused a second request.\n",
            encoding="utf-8",
        )
    finally:
        browser.close()
