"""Verify the four async list states through real Chromium clicks."""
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
source = (Path(__file__).parent / "lib/async_list_view.dart").read_text(encoding="utf-8")
code = source[source.index("enum ListStatus"):source.index("class AsyncListView")].strip()
with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="空数据与异常状态封装", day="012", code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width": 540, "height": 960}, device_scale_factor=1)
        page.set_default_timeout(20000)
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")

        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')

        def wait(identifier, timeout=10000):
            node(identifier).wait_for(state="attached", timeout=timeout)

        def click(identifier):
            wait(identifier)
            box = node(identifier).bounding_box()
            if not box or box["width"] <= 0 or box["height"] <= 0:
                raise RuntimeError(f"Missing control: {identifier}")
            page.mouse.click(box["x"] + box["width"]/2, box["y"] + box["height"]/2)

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

        wait("status-empty", 90000)
        page.wait_for_timeout(200)
        page.screenshot(path=str(out / "initial.png"))
        page.screenshot(path=str(out / "empty.png"))
        capture(0.8)
        click("load-error")
        wait("status-loading")
        page.screenshot(path=str(out / "loading.png"))
        capture(0.4)
        wait("status-error")
        wait("retry")
        page.screenshot(path=str(out / "error.png"))
        capture(1)
        click("retry")
        wait("status-loading")
        capture(0.4)
        wait("status-data")
        page.wait_for_timeout(200)
        wait("item-Flutter")
        wait("item-Dart")
        wait("item-Widgets")
        page.screenshot(path=str(out / "preview.png"))
        capture(1.4)
        click("load-empty")
        wait("status-empty")
        capture(0.8)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Real Chromium clicks exercised empty, loading, error, retry "
            "to data and return to empty. Local simulated requests only.\n",
            encoding="utf-8")
    except Exception:
        if "page" in locals() and not page.is_closed():
            page.screenshot(path=str(out / "capture-failure.png"))
        raise
    finally:
        browser.close()
