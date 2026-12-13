"""Record a real Flutter Web countdown and assert the resend guard."""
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
source = (Path(__file__).parent / "lib/countdown_controller.dart").read_text(encoding="utf-8")
start = source.index("  bool start()")
end = source.index("\n  @override", start)
code = "\n".join(line[2:] if line.startswith("  ") else line
                 for line in source[start:end].strip("\n").splitlines())

with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="验证码倒计时", day="005", code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width": 540, "height": 960}, device_scale_factor=1)
        page.set_default_timeout(20000)
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")
        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')
        node("send-count-0").wait_for(state="attached", timeout=90000)
        node("remaining-0").wait_for(state="attached")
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
        def click():
            box = node("send-button").bounding_box()
            if not box or box["width"] <= 0 or box["height"] <= 0:
                raise RuntimeError("Cannot locate real send button")
            page.mouse.click(box["x"] + box["width"]/2, box["y"] + box["height"]/2)
        capture(1)
        click()
        node("send-count-1").wait_for(state="attached", timeout=3000)
        node("remaining-4").wait_for(state="attached", timeout=1000)
        for _ in range(4):
            click()
        assert node("send-count-1").count() == 1
        page.screenshot(path=str(out / "loading.png"))
        capture(4.6)
        node("remaining-0").wait_for(state="attached", timeout=5000)
        assert node("send-count-1").count() == 1
        page.screenshot(path=str(out / "preview.png"))
        capture(1)
        click()
        node("send-count-2").wait_for(state="attached", timeout=3000)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Real Chromium clicks started a four-second cooldown; four additional clicks "
            "did not increase the send count. At expiry the button accepted a new click. "
            "Sends are simulated; no SMS was sent.\n", encoding="utf-8")
    finally:
        browser.close()
