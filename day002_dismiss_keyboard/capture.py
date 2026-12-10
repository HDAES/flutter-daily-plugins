"""Capture real focus, typing and blur from the compiled Flutter Web demo."""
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
source = (Path(__file__).parent / "lib/dismiss_keyboard.dart").read_text(encoding="utf-8")
start = source.index("    return GestureDetector(")
end = source.index("\n  }", start)
code = "\n".join(line[4:] for line in source[start:end].splitlines())

with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="点击空白区域收起键盘", day="002",
                  code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width":540,"height":960}, device_scale_factor=1)
        page.set_default_timeout(20000)
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")

        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')

        def wait(identifier, timeout=10000):
            node(identifier).wait_for(state="attached", timeout=timeout)

        def click(identifier):
            element = node(identifier)
            element.wait_for(state="attached")
            box = element.bounding_box()
            if not box or box["width"] <= 0 or box["height"] <= 0:
                raise RuntimeError(f"Invalid bounds: {identifier}")
            page.mouse.click(box["x"] + box["width"]/2, box["y"] + box["height"]/2)

        wait("focus-inactive", 90000)
        wait("text-empty")
        page.wait_for_timeout(500)
        page.screenshot(path=str(out / "initial.png"))
        page.evaluate("""() => {
          const ring = document.createElement('div');
          ring.style.cssText = 'position:fixed;width:36px;height:36px;border:3px solid #1e88e5;border-radius:50%;pointer-events:none;z-index:2147483647;transform:translate(-50%,-50%);display:none';
          document.body.appendChild(ring);
          window.addEventListener('pointerdown', e => {
            ring.style.left = e.clientX + 'px'; ring.style.top = e.clientY + 'px';
            ring.style.display = 'block';
            clearTimeout(ring._timer);
            ring._timer = setTimeout(() => ring.style.display = 'none', 450);
          }, true);
        }""")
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

        capture(1)
        click("demo-input")
        wait("focus-active")
        capture(0.6)
        for char in "Flutter":
            page.keyboard.type(char)
            capture(0.16)
        wait("text-present")
        page.screenshot(path=str(out / "focused.png"))
        capture(1.3)
        click("blank-area")
        wait("focus-inactive")
        wait("text-present")
        capture(2)
        page.screenshot(path=str(out / "preview.png"))
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: real browser focused the Flutter TextField, typed text, "
            "tapped the background, and observed loss of focus with text retained.\n"
            "Desktop Web demonstrates focus only, not a mobile OS keyboard.\n",
            encoding="utf-8",
        )
    finally:
        browser.close()
