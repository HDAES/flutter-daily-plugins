"""Record the Flutter timeout demo and verify both terminal states."""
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
code = (Path(__file__).parent / "lib/request_with_retry.dart").read_text(encoding="utf-8")
with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="请求超时与有限重试", day="014", code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width": 540, "height": 960},
                                device_scale_factor=1, has_touch=True)
        page.set_default_timeout(20000)
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")

        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')

        def wait(identifier, timeout=10000):
            node(identifier).wait_for(state="attached", timeout=timeout)

        def tap(identifier):
            wait(identifier)
            box = node(identifier).bounding_box()
            if not box or box["width"] <= 0 or box["height"] <= 0:
                raise RuntimeError(f"Missing control: {identifier}")
            page.touchscreen.tap(box["x"] + box["width"]/2, box["y"] + box["height"]/2)

        fps = 12
        frame = 0

        def snapshot():
            global frame
            page.screenshot(path=str(frames / f"{frame:05d}.png"))
            frame += 1

        def capture(seconds):
            start = time.monotonic()
            for i in range(round(seconds * fps)):
                delay = start + i/fps - time.monotonic()
                if delay > 0:
                    time.sleep(delay)
                snapshot()

        wait("status-Ready", 90000)
        page.wait_for_timeout(250)
        page.screenshot(path=str(out / "initial.png"))
        capture(0.6)

        def exercise(button, result, image):
            tap(button)
            wait("status-Requesting")
            if result == "Success":
                page.screenshot(path=str(out / "loading.png"))
            capture(1.4)
            wait("event-Timed out · retry in 500 ms")
            capture(1.0)
            wait("event-Timed out · retry in 1000 ms")
            capture(1.3)
            wait("status-" + result)
            wait("event-Attempt 3 of 3")
            wait("event-Received data" if result == "Success"
                 else "event-Timed out · retry limit reached")
            page.screenshot(path=str(out / image))
            capture(0.8)

        exercise("recover", "Success", "preview.png")
        exercise("exhaust", "Failed", "failed.png")
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Chromium verified both 500/1000 ms retry messages, "
            "success on attempt three and failure at the retry limit. "
            "All requests were simulated.\n", encoding="utf-8")
    except Exception:
        if "page" in locals() and not page.is_closed():
            page.screenshot(path=str(out / "capture-failure.png"))
        raise
    finally:
        browser.close()
