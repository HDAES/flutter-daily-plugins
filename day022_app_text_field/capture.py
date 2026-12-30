"""Verify real Flutter Web pointer/keyboard input and field actions."""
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
source = (Path(__file__).parent / "lib/app_text_field.dart").read_text(encoding="utf-8")
start = source.index("            onPressed: () {")
end = source.index("\n          ),", start)
code = "\n".join(line[12:] if line.startswith(" " * 12) else line
                 for line in source[start:end].splitlines())
code += "\n\n// Password field\nobscureText: widget.password && _obscured,\n\n// Caller-owned controller\nvalidator: widget.validator,"

with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="通用输入框组件封装", day="022",
                  code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width": 540, "height": 960},
                                device_scale_factor=1)
        errors = []
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.goto(args.url, wait_until="networkidle")

        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')

        def wait(identifier, timeout=15000):
            node(identifier).wait_for(state="attached", timeout=timeout)

        def click(identifier, field=False):
            wait(identifier)
            box = node(identifier).bounding_box()
            if not box or box["width"] <= 0 or box["height"] <= 0:
                raise RuntimeError(f"Cannot locate {identifier}")
            page.mouse.click(box["x"] + (min(80, box["width"]/2) if field else box["width"]/2),
                             box["y"] + (min(24, box["height"]/2) if field else box["height"]/2))

        editor_ready = """expected => {
            let editor = document.activeElement;
            while (editor?.shadowRoot?.activeElement) {
                editor = editor.shadowRoot.activeElement;
            }
            return !!editor?.matches('input, textarea') && editor.value === expected;
        }"""

        def enter(identifier, value):
            click(identifier, field=True)
            page.wait_for_function(editor_ready, arg="", timeout=5000)
            page.keyboard.type(value, delay=45)
            page.wait_for_function(editor_ready, arg=value, timeout=5000)

        fps, frame = 12, 0

        def capture(seconds):
            global frame
            start = time.monotonic()
            for i in range(round(seconds * fps)):
                time.sleep(max(0, start + i / fps - time.monotonic()))
                page.screenshot(path=str(frames / f"{frame:05d}.png"))
                frame += 1

        wait("form-ready", 90000)
        wait("submissions-0")
        page.wait_for_timeout(300)
        page.screenshot(path=str(out / "initial.png"))
        capture(0.7)

        click("submit-form")
        wait("form-invalid")
        wait("submissions-0")
        page.wait_for_timeout(300)
        page.screenshot(path=str(out / "loading.png"))
        capture(0.8)

        enter("name-input", "Demo")
        wait("name-length-4")
        wait("name-input-clear")
        capture(0.6)
        click("name-input-clear")
        wait("name-length-0")
        node("name-input-clear").wait_for(state="detached")
        capture(0.6)
        enter("name-input", "Flutter")
        wait("name-length-7")
        enter("password-input", "Demo1234")
        wait("password-input-hidden")
        capture(0.6)
        click("password-input-hidden")
        wait("password-input-shown")
        node("password-input-hidden").wait_for(state="detached")
        capture(0.7)
        click("password-input-shown")
        wait("password-input-hidden")
        node("password-input-shown").wait_for(state="detached")
        click("submit-form")
        wait("form-valid")
        wait("submissions-1")
        wait("name-length-7")
        page.wait_for_timeout(300)
        page.screenshot(path=str(out / "preview.png"))
        capture(1.5)
        if errors:
            raise RuntimeError(errors)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: real Flutter Web typing, clear button, password visibility toggle, "
            "empty form rejection and corrected form acceptance; exactly one local "
            "validation accepted. Fictional password only; no network submission.\n",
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
