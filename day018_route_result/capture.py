"""Verify typed arguments and real route results in Chromium."""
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
source = (Path(__file__).parent / "lib/main.dart").read_text(encoding="utf-8")
code = source[source.index("  Future<void> _edit()"):source.index("\n  @override\n  Widget build", source.index("  Future<void> _edit()"))].strip()
code += "\n\n// On the selection page:\nNavigator.of(context).pop<Delivery>(option);"

with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="路由参数传递与结果回调", day="018", code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width": 540, "height": 960}, device_scale_factor=1)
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
                raise RuntimeError(f"Missing control: {identifier}")
            page.mouse.click(box["x"] + box["width"]/2, box["y"] + box["height"]/2)

        fps, frame = 12, 0

        def capture(seconds):
            global frame
            start = time.monotonic()
            for i in range(round(seconds * fps)):
                time.sleep(max(0, start + i/fps - time.monotonic()))
                page.screenshot(path=str(frames / f"{frame:05d}.png"))
                frame += 1

        def stage(identifier, image, seconds=1.0):
            wait(identifier)
            page.wait_for_timeout(400)
            page.screenshot(path=str(out / image))
            capture(seconds)

        wait("delivery-standard", 90000)
        stage("outcome-ready", "initial.png")
        click("edit-delivery")
        wait("order-argument")
        stage("argument-standard", "loading.png")
        click("choose-express")
        wait("delivery-express")
        stage("outcome-confirmed", "preview.png", 1.4)
        click("edit-delivery")
        stage("argument-express", "reopened.png")
        click("cancel")
        wait("delivery-express")
        stage("outcome-cancelled", "cancelled.png", 1.4)
        if errors:
            raise RuntimeError(errors)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Chromium clicked real Flutter routes; initial Standard argument, "
            "confirmed Express result, reopened with Express argument, cancelled "
            "without changing Express.\n", encoding="utf-8")
    except Exception:
        if "page" in locals() and not page.is_closed():
            try:
                page.screenshot(path=str(out / "capture-failure.png"), timeout=3000)
            except Exception as error:
                print("Failure screenshot unavailable:", error)
        raise
    finally:
        browser.close()
