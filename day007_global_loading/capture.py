"""Record real Flutter Web loading, success, and failure recovery."""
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
source = (Path(__file__).parent / "lib/global_loading.dart").read_text(encoding="utf-8")
start = source.index("class GlobalLoading")
end = source.index("\n/// Place above", start)
code = source[start:end].strip()

with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="全局 Loading 加载弹窗", day="007", code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width":540,"height":960}, device_scale_factor=1)
        page.set_default_timeout(20000)
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")
        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')
        def click_position(identifier):
            box = node(identifier).bounding_box()
            if not box or box["width"] <= 0 or box["height"] <= 0:
                raise RuntimeError(f"Cannot locate {identifier}")
            return box["x"]+box["width"]/2, box["y"]+box["height"]/2
        overlay = node("global-loading-overlay")
        node("status-Ready").wait_for(state="attached", timeout=90000)
        page.wait_for_timeout(500)
        page.screenshot(path=str(out / "initial.png"))
        fps = 12
        frame = 0
        def capture(seconds):
            global frame
            begin = time.monotonic()
            for i in range(round(seconds * fps)):
                delay = begin + i / fps - time.monotonic()
                if delay > 0:
                    time.sleep(delay)
                page.screenshot(path=str(frames / f"{frame:05d}.png"))
                frame += 1
        capture(0.5)
        x, y = click_position("request-success")
        page.mouse.click(x, y)
        overlay.wait_for(state="attached", timeout=3000)
        page.screenshot(path=str(out / "loading.png"))
        # Repeated actual clicks must not start more work while the barrier is visible.
        page.mouse.click(x, y, click_count=2)
        capture(1.5)
        overlay.wait_for(state="detached", timeout=6000)
        node("status-Success").wait_for(state="attached", timeout=3000)
        node("request-count-1").wait_for(state="attached", timeout=3000)
        page.screenshot(path=str(out / "preview.png"))
        capture(0.5)
        page.mouse.click(*click_position("request-error"))
        overlay.wait_for(state="attached", timeout=3000)
        capture(1.5)
        overlay.wait_for(state="detached", timeout=6000)
        node("status-Failed").wait_for(state="attached", timeout=3000)
        node("request-count-2").wait_for(state="attached", timeout=3000)
        page.screenshot(path=str(out / "failure.png"))
        capture(0.8)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Real Chromium clicks displayed the loading overlay, blocked duplicate clicks, "
            "removed the overlay on success and failure, and allowed the next operation.\n",
            encoding="utf-8")
    finally:
        browser.close()
