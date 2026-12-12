"""Capture real clipboard writes in a fresh isolated Chromium context."""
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
source = (Path(__file__).parent / "lib/clipboard_copy_button.dart").read_text(encoding="utf-8")
start = source.index("  Future<void> _copy()")
end = source.index("\n  @override", start)
code = "\n".join(line[2:] if line.startswith("  ") else line
                 for line in source[start:end].strip("\n").splitlines())

with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="一键复制文本与剪贴板", day="004", code=code, out=out / "code.png")
        context = browser.new_context(viewport={"width":540,"height":960},
                                      device_scale_factor=1,
                                      permissions=["clipboard-read", "clipboard-write"])
        page = context.new_page()
        page.set_default_timeout(20000)
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")
        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')
        node("copy-status-ready").wait_for(state="attached", timeout=90000)
        node("copy-button").wait_for(state="attached")
        page.bring_to_front()
        page.evaluate("navigator.clipboard.writeText('BEFORE-COPY')")
        assert page.evaluate("navigator.clipboard.readText()") == "BEFORE-COPY"
        page.wait_for_timeout(500)
        page.screenshot(path=str(out / "initial.png"))
        fps = 12
        frame = 0
        def capture(seconds):
            global frame
            begin = time.monotonic()
            for i in range(round(seconds * fps)):
                delay = begin + i/fps - time.monotonic()
                if delay > 0:
                    time.sleep(delay)
                page.screenshot(path=str(frames / f"{frame:05d}.png"))
                frame += 1
        capture(1.5)
        box = node("copy-button").bounding_box()
        if not box or box["width"] <= 0 or box["height"] <= 0:
            raise RuntimeError("Cannot locate real copy button")
        page.mouse.click(box["x"] + box["width"]/2, box["y"] + box["height"]/2)
        node("copy-status-copied").wait_for(state="attached")
        actual = page.evaluate("navigator.clipboard.readText()")
        assert actual == "FLUTTER-004", f"Wrong clipboard content: {actual!r}"
        page.wait_for_timeout(300)
        page.screenshot(path=str(out / "preview.png"))
        capture(3.5)
        context.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Real Chromium mouse click invoked Flutter Clipboard.setData. "
            "Browser clipboard changed from BEFORE-COPY to FLUTTER-004, "
            "and the app showed the copied status.\n", encoding="utf-8")
    finally:
        browser.close()
