"""Record actual Flutter Web offline and recovery using Chromium networking."""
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
source = (Path(__file__).parent / "lib/network_monitor.dart").read_text(encoding="utf-8")
code = source[source.index("  Future<void> refresh()"):source.index("  @override\n  void dispose()")].strip()

with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="网络连接状态与离线提示", day="019",
                  code=code, out=out / "code.png")
        context = browser.new_context(viewport={"width": 540, "height": 960},
                                      device_scale_factor=1)
        page = context.new_page()
        errors = []
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.goto(args.url, wait_until="networkidle")

        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')

        def wait(identifier, timeout=15000):
            node(identifier).wait_for(state="attached", timeout=timeout)

        fps, frame = 12, 0

        def capture(seconds):
            global frame
            start = time.monotonic()
            for i in range(round(seconds * fps)):
                time.sleep(max(0, start + i / fps - time.monotonic()))
                page.screenshot(path=str(frames / f"{frame:05d}.png"))
                frame += 1

        wait("status-available", 90000)
        page.wait_for_timeout(350)
        page.screenshot(path=str(out / "initial.png"))
        capture(1.2)

        context.set_offline(True)
        page.wait_for_function("navigator.onLine === false")
        wait("status-offline")
        wait("offline-banner")
        page.wait_for_timeout(350)
        page.screenshot(path=str(out / "loading.png"))
        page.screenshot(path=str(out / "preview.png"))
        capture(2.2)

        context.set_offline(False)
        page.wait_for_function("navigator.onLine === true")
        wait("status-available")
        node("offline-banner").wait_for(state="detached", timeout=15000)
        page.wait_for_timeout(350)
        page.screenshot(path=str(out / "recovered.png"))
        capture(1.8)
        if errors:
            raise RuntimeError(errors)
        context.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Chromium set_offline changed navigator.onLine, Flutter "
            "showed offline banner, then removed it on network recovery. "
            "Native connectivity and external API reachability not verified.\n",
            encoding="utf-8")
    except Exception:
        if "page" in locals() and not page.is_closed():
            try:
                page.screenshot(path=str(out / "capture-failure.png"), timeout=3000)
            except Exception as error:
                print("Failure screenshot unavailable:", error)
        raise
    finally:
        browser.close()
