"""Verify actual Flutter theme changes in Chromium and record the demo."""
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
code = source[source.index("  @override\n  Widget build(BuildContext context) => ValueListenableBuilder"):source.index("\n}\n\nclass ThemePage")].strip()
with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="全局主题与深色模式", day="017", code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width": 540, "height": 960},
                                device_scale_factor=1, color_scheme="light")
        page.set_default_timeout(20000)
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

        def snapshot():
            global frame
            page.screenshot(path=str(frames / f"{frame:05d}.png"))
            frame += 1

        def capture(seconds):
            start = time.monotonic()
            for i in range(round(seconds * fps)):
                time.sleep(max(0, start + i/fps - time.monotonic()))
                snapshot()

        def verify(mode, brightness, image, seconds=0.9):
            wait("mode-" + mode)
            wait("brightness-" + brightness)
            page.wait_for_timeout(350)
            page.screenshot(path=str(out / image))
            capture(seconds)

        wait("mode-system", 90000)
        verify("system", "light", "initial.png")
        click("choose-dark")
        verify("dark", "dark", "preview.png", 1.2)
        page.emulate_media(color_scheme="dark")
        click("choose-light")
        verify("light", "light", "light.png")
        click("choose-system")
        verify("system", "dark", "system-dark.png")
        page.emulate_media(color_scheme="light")
        verify("system", "light", "system-light.png", 1.2)
        if errors:
            raise RuntimeError(errors)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: real Chromium clicks changed explicit dark/light mode; "
            "system mode followed browser prefers-color-scheme dark and light.\n",
            encoding="utf-8")
    except Exception:
        if "page" in locals() and not page.is_closed():
            try:
                page.screenshot(path=str(out / "capture-failure.png"), timeout=3000)
            except Exception as screenshot_error:
                print("Failure screenshot unavailable:", screenshot_error)
        raise
    finally:
        browser.close()
