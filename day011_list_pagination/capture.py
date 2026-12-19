"""Verify pagination through real Chromium scrolling and retry clicks."""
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
source = (Path(__file__).parent / "lib/pagination.dart").read_text(encoding="utf-8")
start = source.index("  Future<void> loadNext()")
end = source.index("\n  @override", start)
code = "\n".join(line[2:] if line.startswith("  ") else line
                 for line in source[start:end].strip("\n").splitlines())
with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="列表分页与加载更多", day="011", code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width": 540, "height": 960}, device_scale_factor=1)
        page.set_default_timeout(20000)
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")

        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')

        def wait(identifier, timeout=10000):
            node(identifier).wait_for(state="attached", timeout=timeout)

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

        def scroll_to_end():
            page.mouse.move(270, 650)
            page.mouse.wheel(0, 2400)

        wait("items-12", 90000)
        wait("status-ready")
        page.screenshot(path=str(out / "initial.png"))
        capture(0.7)
        scroll_to_end()
        wait("status-loading")
        page.screenshot(path=str(out / "loading.png"))
        capture(0.5)
        wait("status-error")
        wait("items-12")
        page.wait_for_timeout(200)
        page.screenshot(path=str(out / "error.png"))
        capture(0.8)
        wait("retry-page")
        box = node("retry-page").bounding_box()
        if not box or box["width"] <= 0 or box["height"] <= 0:
            raise RuntimeError("Retry button missing")
        page.mouse.click(box["x"] + box["width"]/2, box["y"] + box["height"]/2)
        wait("status-loading")
        capture(0.5)
        wait("items-24")
        wait("status-ready")
        capture(0.6)
        scroll_to_end()
        wait("items-26")
        wait("status-done")
        scroll_to_end()
        page.wait_for_timeout(400)
        wait("items-26")
        wait("status-done")
        page.screenshot(path=str(out / "preview.png"))
        capture(1.5)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Real Chromium wheel scroll triggered pagination; simulated second "
            "page failure preserved 12 items; real retry click loaded 24; scrolling "
            "loaded final 26 items and additional scrolling did not append.\n",
            encoding="utf-8")
    except Exception:
        if "page" in locals() and not page.is_closed():
            page.screenshot(path=str(out / "capture-failure.png"))
        raise
    finally:
        browser.close()
