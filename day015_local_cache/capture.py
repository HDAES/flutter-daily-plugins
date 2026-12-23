"""Verify real Web persistence and TTL states in Chromium."""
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
source = (Path(__file__).parent / "lib/ttl_cache.dart").read_text(encoding="utf-8")
code = source[source.index("  Future<String?> read(String key) async"):source.index("  Future<void> clear")].strip()
with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="本地缓存与 TTL 过期", day="015", code=code, out=out / "code.png")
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

        def action(button, status, image=None, seconds=0.8):
            click(button)
            wait("status-" + status)
            page.wait_for_timeout(180)
            if image:
                page.screenshot(path=str(out / image))
            capture(seconds)

        wait("status-Ready", 90000)
        page.wait_for_timeout(250)
        page.screenshot(path=str(out / "initial.png"))
        capture(0.7)
        action("read", "Miss", "miss.png")
        action("save", "Saved", "saved.png")
        # Same browser context, real reload: not just a new Dart object.
        page.reload(wait_until="networkidle")
        wait("status-Ready", 90000)
        action("read", "Hit", "preview.png", 1.2)
        action("expire", "Expired", "expired.png", 1.2)
        action("read", "Hit")
        action("clear", "Cleared", "cleared.png")
        page.reload(wait_until="networkidle")
        wait("status-Ready", 90000)
        action("read", "Miss", seconds=1.2)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Chromium verified miss, save, persistent hit after reload, "
            "simulated expiry, normal hit, scoped clear and miss after reload.\n",
            encoding="utf-8")
    except Exception:
        if "page" in locals() and not page.is_closed():
            page.screenshot(path=str(out / "capture-failure.png"))
        raise
    finally:
        browser.close()
