"""Capture actual Flutter Web SnackBars and check replacement/dismissal."""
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
source = (Path(__file__).parent / "lib/global_toast.dart").read_text(encoding="utf-8")
start = source.index("  bool show(")
end = source.index("\n  void dismiss()", start)
code = "\n".join(line[2:] if line.startswith("  ") else line
                 for line in source[start:end].strip("\n").splitlines())

with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="全局 Toast 消息提示", day="006", code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width":540,"height":960}, device_scale_factor=1)
        page.set_default_timeout(20000)
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")
        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')
        def message(value):
            return node(f"toast-message-{value}")
        node("toast-count-0").wait_for(state="attached", timeout=90000)
        page.wait_for_timeout(500)
        page.screenshot(path=str(out / "initial.png"))
        fps = 12
        frame = 0
        def capture(seconds):
            global frame
            begin = time.monotonic()
            for i in range(round(seconds * fps)):
                delay = begin + i / fps - time.monotonic()
                if delay > 0:
                    time.sleep(delay)
                page.screenshot(path=str(frames / f"{frame:05d}.png"))
                frame += 1
        def click(identifier):
            box = node(identifier).bounding_box()
            if not box or box["width"] <= 0 or box["height"] <= 0:
                raise RuntimeError(f"Cannot locate {identifier}")
            page.mouse.click(box["x"]+box["width"]/2, box["y"]+box["height"]/2)
        capture(0.8)
        click("toast-success")
        node("toast-count-1").wait_for(state="attached", timeout=3000)
        message("Saved successfully").wait_for(state="attached", timeout=3000)
        page.wait_for_timeout(300)
        page.screenshot(path=str(out / "loading.png"))
        capture(0.8)
        click("toast-error")
        node("toast-count-2").wait_for(state="attached", timeout=3000)
        message("Network error").wait_for(state="attached", timeout=3000)
        message("Saved successfully").wait_for(state="detached", timeout=3000)
        page.wait_for_timeout(300)
        page.screenshot(path=str(out / "preview.png"))
        capture(0.8)
        click("toast-dismiss")
        message("Network error").wait_for(state="detached", timeout=3000)
        capture(1.1)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Real Chromium clicks displayed a success SnackBar, replaced it with "
            "an error SnackBar without queuing the old one, and dismissed the visible message.\n",
            encoding="utf-8")
    finally:
        browser.close()
