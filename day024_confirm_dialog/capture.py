"""Capture actual Flutter Web dialog interactions."""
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
source = (Path(__file__).parent / "lib/confirm_dialog.dart").read_text()
code = source[source.index("Future<bool?>"):source.index("        actions: [")].strip()
code += "\n        actions: [\n          // Cancel: Navigator.pop(dialogContext, false)\n          // Confirm: Navigator.pop(dialogContext, true)\n        ],\n      );\n    },\n  );\n}"

with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    page = None
    try:
        code_card(browser, title="通用确认弹窗", day="024", code=code,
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

        def check_count(count):
            wait(f"deleted-count-{count}")

        wait("state-ready", 90000)
        check_count(0)
        page.screenshot(path=str(out / "initial.png"))
        capture(0.6)

        click("open-dialog")
        wait("dialog-confirm")
        page.screenshot(path=str(out / "dialog.png"))
        capture(1.4)
        click("dialog-cancel")
        wait("state-cancelled")
        check_count(0)
        capture(0.8)

        click("open-dialog")
        wait("dialog-confirm")
        page.mouse.click(12, 12)
        wait("state-dismissed")
        check_count(0)
        capture(0.8)

        click("open-dialog")
        wait("dialog-confirm")
        capture(1.2)
        click("dialog-confirm")
        wait("state-confirmed")
        check_count(1)
        page.screenshot(path=str(out / "preview.png"))
        capture(1.4)
        if errors:
            raise RuntimeError(errors)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Chromium pointer interactions verified explicit cancel, "
            "barrier dismissal and confirm. Only confirmation incremented "
            "the simulated deletion count. No real data was deleted.\n",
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
