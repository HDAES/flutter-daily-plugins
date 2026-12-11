"""Record real Flutter Web typing and verify the debounced dispatch count."""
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
source = (Path(__file__).parent / "lib/debouncer.dart").read_text(encoding="utf-8")
start = source.index("  void run(")
end = source.index("\n  void cancel", start)
code = "\n".join(line[2:] if line.startswith("  ") else line
                 for line in source[start:end].strip().splitlines())
with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="搜索输入框防抖", day="003",
                  code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width":540,"height":960}, device_scale_factor=1)
        page.set_default_timeout(20000)
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")

        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')

        def wait(identifier, timeout=10000):
            node(identifier).wait_for(state="attached", timeout=timeout)

        wait("requests-0", 90000)
        wait("changes-0")
        page.wait_for_timeout(500)
        page.screenshot(path=str(out / "initial.png"))
        fps = 12
        frame = 0

        def snapshot():
            global frame
            page.screenshot(path=str(frames / f"{frame:05d}.png"))
            frame += 1

        def capture(seconds):
            begin = time.monotonic()
            for i in range(round(seconds * fps)):
                delay = begin + i/fps - time.monotonic()
                if delay > 0:
                    time.sleep(delay)
                snapshot()

        capture(1)
        box = node("search-input").bounding_box()
        if not box or box["width"] <= 0 or box["height"] <= 0:
            raise RuntimeError("Could not locate real Flutter input")
        page.mouse.click(box["x"] + box["width"]/2, box["y"] + box["height"]/2)
        capture(0.5)
        for char in "Flutter":
            page.keyboard.type(char)
            snapshot()
            page.wait_for_timeout(65)
        wait("changes-7", 300)
        wait("requests-0", 300)
        wait("search-waiting", 300)
        page.screenshot(path=str(out / "loading.png"))
        capture(2.3)
        wait("requests-1")
        wait("last-search-Flutter")
        wait("search-idle")
        wait("changes-7")
        page.screenshot(path=str(out / "preview.png"))
        capture(1.2)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Chromium typed seven real characters into the Flutter TextField; "
            "zero simulated requests during input, exactly one after the quiet interval, "
            "with the final query Flutter. No real API was called.\n",
            encoding="utf-8",
        )
    finally:
        browser.close()
