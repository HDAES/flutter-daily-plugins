"""Record the real Flutter Web PopScope flow; native exit is simulated."""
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
source = (Path(__file__).parent / "lib/double_back_exit.dart").read_text(encoding="utf-8")
start = source.index("  bool registerBack()")
end = source.index("\n  void reset()", start)
code = "\n".join(line[2:] if line.startswith("  ") else line
                 for line in source[start:end].splitlines())
with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="双击返回退出应用", day="010",
                  code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width": 540, "height": 960}, device_scale_factor=1)
        page.set_default_timeout(20000)
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")

        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')

        def wait(identifier, timeout=10000):
            node(identifier).wait_for(state="attached", timeout=timeout)

        def back():
            box = node("try-back").bounding_box()
            if not box or box["width"] <= 0 or box["height"] <= 0:
                raise RuntimeError("Cannot locate real Flutter back button")
            page.mouse.click(box["x"] + box["width"]/2,
                             box["y"] + box["height"]/2)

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

        wait("back-ready", 90000)
        wait("requests-0")
        page.wait_for_timeout(500)
        page.screenshot(path=str(out / "initial.png"))
        capture(0.7)
        back()
        wait("back-armed")
        wait("requests-0")
        page.wait_for_timeout(250)
        page.screenshot(path=str(out / "armed.png"))
        capture(2.0)
        wait("back-ready")
        wait("requests-0")
        page.screenshot(path=str(out / "expired.png"))
        capture(0.4)
        back()
        wait("back-armed")
        wait("requests-0")
        capture(0.35)
        back()
        wait("back-exit-requested")
        wait("requests-1")
        page.wait_for_timeout(250)
        page.screenshot(path=str(out / "preview.png"))
        capture(1.2)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Real Chromium clicks triggered Flutter Navigator.maybePop and "
            "PopScope; first back blocked, confirmation expired, and two timely "
            "back attempts requested exactly one simulated exit. No native exit "
            "or browser close was attempted. Android device behavior not tested.\n",
            encoding="utf-8")
    except Exception:
        if "page" in locals() and not page.is_closed():
            page.screenshot(path=str(out / "capture-failure.png"))
        raise
    finally:
        browser.close()
