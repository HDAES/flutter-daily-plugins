"""Record actual Flutter Web pagination and touch-driven pull to refresh."""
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
source = (Path(__file__).parent / "lib/refresh_controller.dart").read_text(encoding="utf-8")
start = source.index("      final firstPage")
end = source.index("    } catch", start)
code = "Future<void> refresh() async {\n  final generation = ++_generation;\n  // Load page 1 and ignore stale results.\n"
code += "\n".join("  " + line[6:] for line in source[start:end].strip("\n").splitlines())
code += "\n}\n\n// Allow overscroll even with a short list.\nRefreshIndicator(\n  onRefresh: controller.refresh,\n  child: ListView(\n    physics: const AlwaysScrollableScrollPhysics(),\n  ),\n)"
with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="下拉刷新与列表数据重置", day="013", code=code, out=out / "code.png")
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

        wait("status-ready", 90000)
        wait("items-3")
        wait("next-page-2")
        page.wait_for_timeout(250)
        page.screenshot(path=str(out / "initial.png"))
        capture(0.7)
        tap("load-more")
        wait("status-loading-more")
        capture(0.4)
        wait("items-6")
        wait("next-page-3")
        wait("status-ready")
        page.screenshot(path=str(out / "paginated.png"))
        capture(0.8)

        # Dispatch real touchscreen movement, not synthetic DOM events.
        cdp = page.context.new_cdp_session(page)
        cdp.send("Input.dispatchTouchEvent", {
            "type": "touchStart", "touchPoints": [{"x": 270, "y": 340}]
        })
        for i in range(1, 15):
            cdp.send("Input.dispatchTouchEvent", {
                "type": "touchMove",
                "touchPoints": [{"x": 270, "y": 340 + i * 27}]
            })
            page.wait_for_timeout(35)
            if i % 3 == 0:
                snapshot()
        cdp.send("Input.dispatchTouchEvent", {"type": "touchEnd", "touchPoints": []})
        wait("status-refreshing")
        page.screenshot(path=str(out / "loading.png"))
        capture(0.5)
        wait("status-ready")
        wait("items-3")
        wait("next-page-2")
        page.wait_for_timeout(400)
        page.screenshot(path=str(out / "preview.png"))
        capture(1.4)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Chromium touch tap loaded the second page (6 items); actual "
            "touch drag refreshed the list, restoring 3 items and next page 2.\n",
            encoding="utf-8")
    except Exception:
        if "page" in locals() and not page.is_closed():
            page.screenshot(path=str(out / "capture-failure.png"))
        raise
    finally:
        browser.close()
