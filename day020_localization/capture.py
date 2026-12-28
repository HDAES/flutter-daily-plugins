"""Verify real Flutter locale selection in Chromium."""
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
code = source[source.index("  @override\n  Widget build(BuildContext context) => ValueListenableBuilder"):source.index("\n}\n\nclass LanguagePage")].strip()
with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="全局国际化与多语言切换", day="020",
                  code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width": 540, "height": 960},
                                device_scale_factor=1, locale="es-ES")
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

        def verify(preference, locale, filename, seconds):
            global frame
            wait("preference-" + preference)
            wait("welcome-" + locale)
            page.wait_for_timeout(350)
            page.screenshot(path=str(out / filename))
            start = time.monotonic()
            for i in range(round(seconds * fps)):
                time.sleep(max(0, start + i/fps - time.monotonic()))
                page.screenshot(path=str(frames / f"{frame:05d}.png"))
                frame += 1

        wait("welcome-es", 90000)
        verify("system", "es", "initial.png", 1.0)
        click("choose-en")
        verify("en", "en", "loading.png", 1.5)
        click("choose-es")
        verify("es", "es", "preview.png", 1.2)
        click("choose-en")
        verify("en", "en", "english.png", 0.8)
        click("choose-system")
        verify("system", "es", "system.png", 1.3)
        if errors:
            raise RuntimeError(errors)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: es-ES Chromium started in system Spanish; real clicks selected "
            "English, Spanish, English, then restored system Spanish.\n",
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
