"""Capture actual Flutter Web bottom sheet interactions."""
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
source = (Path(__file__).parent / "lib/choice_sheet.dart").read_text(encoding="utf-8")
code = source[source.index("Future<T?>"):source.index("        child: SingleChildScrollView(")].strip()
code += "\n        // Scrollable choices; Navigator.pop<T>(sheetContext, value)\n        child: content, // illustrative placeholder\n      ),\n    ),\n  );\n}"

with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    page = None
    try:
        code_card(browser, title="通用底部选择弹窗", day="025", code=code,
                  out=out / "code.png")
        page = browser.new_page(viewport={"width": 540, "height": 960},
                                device_scale_factor=1)
        errors = []
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.goto(args.url, wait_until="networkidle")

        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')

        def wait(identifier, timeout=15000):
            node(identifier).wait_for(state="attached", timeout=timeout)
            page.wait_for_timeout(300)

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

        wait("status-ready", 90000)
        wait("selected-newest")
        page.screenshot(path=str(out / "initial.png"))
        capture(0.8)

        click("open-sheet")
        wait("sheet-choice-2")
        page.screenshot(path=str(out / "sheet.png"))
        capture(1.4)
        click("sheet-choice-2")
        wait("selected-popular")
        wait("status-applied")
        page.screenshot(path=str(out / "preview.png"))
        capture(1.0)

        click("open-sheet")
        wait("sheet-cancel")
        capture(0.8)
        click("sheet-cancel")
        wait("status-dismissed")
        wait("selected-popular")
        capture(0.8)

        click("open-sheet")
        wait("sheet-choice-0")
        page.mouse.click(12, 12)
        node("sheet-choice-0").wait_for(state="detached", timeout=15000)
        wait("selected-popular")
        wait("status-dismissed")
        capture(0.8)
        if errors:
            raise RuntimeError(errors)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Chromium pointer interactions verified typed choice, "
            "explicit cancellation and barrier dismissal. Only choice changed "
            "the selected sort order. No real articles were sorted.\n",
            encoding="utf-8")
    except Exception:
        if page is not None and not page.is_closed():
            try:
                page.screenshot(path=str(out / "capture-failure.png"), timeout=3000)
            except Exception as error:
                print("Failure screenshot unavailable:", error)
        raise
    finally:
        browser.close()
