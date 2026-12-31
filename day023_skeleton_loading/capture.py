"""Record real Flutter Web skeleton and loaded content transitions."""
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
source = (Path(__file__).parent / "lib/skeleton_loader.dart").read_text(encoding="utf-8")
start = source.index("    return RepaintBoundary(")
end = source.index("\n  }\n}", start)
code = source[start:end].strip()

with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="骨架屏加载效果", day="023",
                  code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width": 540, "height": 960},
                                device_scale_factor=1)
        errors = []
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.goto(args.url, wait_until="networkidle")

        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')

        def wait(identifier, timeout=15000):
            node(identifier).wait_for(state="attached", timeout=timeout)

        def click(identifier):
            wait(identifier)
            box = node(identifier).bounding_box()
            if not box or box["width"] <= 0 or box["height"] <= 0:
                raise RuntimeError(f"Cannot locate {identifier}")
            page.mouse.click(box["x"] + box["width"] / 2,
                             box["y"] + box["height"] / 2)
            page.mouse.move(5, 5)

        fps, frame = 12, 0

        def capture(seconds):
            global frame
            start = time.monotonic()
            for i in range(round(seconds * fps)):
                time.sleep(max(0, start + i / fps - time.monotonic()))
                page.screenshot(path=str(frames / f"{frame:05d}.png"))
                frame += 1

        wait("state-ready", 90000)
        wait("article-content")
        page.wait_for_timeout(300)
        page.screenshot(path=str(out / "initial.png"))
        capture(0.8)

        click("start-loading")
        wait("state-loading")
        node("article-content").wait_for(state="detached", timeout=15000)
        page.wait_for_timeout(350)
        page.screenshot(path=str(out / "loading.png"))
        capture(2.2)

        click("finish-loading")
        wait("state-ready")
        wait("article-content")
        node("state-loading").wait_for(state="detached", timeout=15000)
        page.wait_for_timeout(300)
        page.screenshot(path=str(out / "preview.png"))
        capture(1.4)

        click("start-loading")
        wait("state-loading")
        node("article-content").wait_for(state="detached", timeout=15000)
        capture(0.8)
        click("finish-loading")
        wait("state-ready")
        wait("article-content")
        capture(0.8)
        if errors:
            raise RuntimeError(errors)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Chromium pointer interactions switched the real Flutter "
            "list from content to skeleton and back twice. Real content "
            "semantics disappeared during loading and returned afterward. "
            "Manual simulation, no network request.\n", encoding="utf-8")
    except Exception:
        if "page" in locals() and not page.is_closed():
            try:
                page.screenshot(path=str(out / "capture-failure.png"), timeout=3000)
            except Exception as error:
                print("Failure screenshot unavailable:", error)
        raise
    finally:
        browser.close()
