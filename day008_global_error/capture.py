"""Capture actual Flutter error reporting and validate both paths."""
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
source = (Path(__file__).parent / "lib/global_error.dart").read_text(encoding="utf-8")
code = source[source.index("void installGlobalErrorHandlers"):].strip()

with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="全局异常处理", day="008", code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width":540,"height":960}, device_scale_factor=1)
        page.set_default_timeout(20000)
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")
        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')
        def click(identifier):
            box = node(identifier).bounding_box()
            if not box or box["width"] <= 0 or box["height"] <= 0:
                raise RuntimeError(f"Cannot locate {identifier}")
            page.mouse.click(box["x"] + box["width"]/2, box["y"] + box["height"]/2)
        node("error-count-0").wait_for(state="attached", timeout=90000)
        page.wait_for_timeout(500)
        page.screenshot(path=str(out / "initial.png"))
        fps = 12
        frame = 0
        def capture(seconds):
            global frame
            start = time.monotonic()
            for i in range(round(seconds * fps)):
                delay = start + i/fps - time.monotonic()
                if delay > 0:
                    time.sleep(delay)
                page.screenshot(path=str(frames / f"{frame:05d}.png"))
                frame += 1
        capture(1)
        click("framework-error")
        node("error-count-1").wait_for(state="attached")
        node("error-source-Flutter").wait_for(state="attached")
        page.screenshot(path=str(out / "framework.png"))
        capture(2)
        click("async-error")
        node("error-count-2").wait_for(state="attached")
        node("error-source-Async").wait_for(state="attached")
        page.screenshot(path=str(out / "preview.png"))
        capture(2)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Real browser clicks reported framework and uncaught asynchronous errors with the expected source and count.\n",
            encoding="utf-8")
    finally:
        browser.close()
