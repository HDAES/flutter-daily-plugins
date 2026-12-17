"""Exercise the real Flutter form using Chromium pointer and keyboard input."""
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
source = (Path(__file__).parent / "lib/validators.dart").read_text(encoding="utf-8")
code = source[source.index("  static String? email"):source.index("  static String? mainlandMobile")].strip()
code = "\n".join([code.splitlines()[0]] + [
    line[2:] if line.startswith("  ") else line for line in code.splitlines()[1:]
])
code += "\n\n// TextFormField\nvalidator: Validators.email,\n\n// Submit only when valid\nif (formKey.currentState!.validate()) {\n  // Submit data\n}"
with tempfile.TemporaryDirectory() as temp, sync_playwright() as p:
    frames = Path(temp)
    browser = p.chromium.launch(args=["--disable-dev-shm-usage"])
    try:
        code_card(browser, title="表单输入校验", day="009", code=code, out=out / "code.png")
        page = browser.new_page(viewport={"width": 540, "height": 960}, device_scale_factor=1)
        page.set_default_timeout(20000)
        page.on("pageerror", lambda error: print("Browser error:", error))
        page.goto(args.url, wait_until="networkidle")

        def node(identifier):
            return page.locator(f'[flt-semantics-identifier="{identifier}"]')

        def wait(identifier, timeout=10000):
            node(identifier).wait_for(state="attached", timeout=timeout)

        def click(identifier, field=False):
            box = node(identifier).bounding_box()
            if not box or box["width"] <= 0 or box["height"] <= 0:
                raise RuntimeError(f"Cannot locate {identifier}")
            page.mouse.click(box["x"] + box["width"]/2,
                             box["y"] + (min(24, box["height"]/2) if field else box["height"]/2))

        fps = 12
        frame = 0

        def snapshot():
            global frame
            page.screenshot(path=str(frames / f"{frame:05d}.png"))
            frame += 1

        def capture(seconds):
            start = time.monotonic()
            for i in range(round(seconds * fps)):
                delay = start + i / fps - time.monotonic()
                if delay > 0:
                    time.sleep(delay)
                snapshot()

        # Flutter Web may replace the active editor after a pointer event.
        # Follow focus into shadow roots and verify the actual keyboard input.
        editor_ready = """expected => {
            let editor = document.activeElement;
            while (editor?.shadowRoot?.activeElement) {
                editor = editor.shadowRoot.activeElement;
            }
            return !!editor?.matches('input, textarea') && editor.value === expected;
        }"""

        def enter(identifier, value, previous=""):
            click(identifier, field=True)
            capture(0.25)
            page.wait_for_function(editor_ready, arg=previous, timeout=5000)
            if previous:
                page.keyboard.press("Control+A")
                page.keyboard.press("Backspace")
                page.wait_for_function(editor_ready, arg="", timeout=5000)
            page.keyboard.type(value, delay=45)
            page.wait_for_function(editor_ready, arg=value, timeout=5000)
            snapshot()

        wait("form-Ready", 90000)
        wait("submissions-0")
        page.wait_for_timeout(500)
        page.screenshot(path=str(out / "initial.png"))
        capture(0.7)
        click("submit-form")
        wait("form-Invalid")
        wait("submissions-0")
        page.wait_for_timeout(300)
        page.screenshot(path=str(out / "invalid.png"))
        capture(1)
        enter("name-input", "Demo")
        enter("email-input", "invalid")
        enter("phone-input", "19900000000")
        enter("password-input", "Demo1234")
        click("submit-form")
        wait("form-Invalid")
        wait("submissions-0")
        page.wait_for_timeout(300)
        page.screenshot(path=str(out / "invalid-email.png"))
        capture(1)
        enter("email-input", "demo@example.com", previous="invalid")
        click("submit-form")
        wait("form-Valid")
        wait("submissions-1")
        page.wait_for_timeout(300)
        page.screenshot(path=str(out / "preview.png"))
        capture(1.6)
        page.close()
        encode_video(frames, out, fps)
        (out / "browser-test-report.txt").write_text(
            "PASS: Real Chromium clicks rejected empty and malformed form input; "
            "typing corrected values permitted exactly one local simulated submission. "
            "No network submission.\n", encoding="utf-8")
    except Exception:
        if "page" in locals() and not page.is_closed():
            page.screenshot(path=str(out / "capture-failure.png"))
        raise
    finally:
        browser.close()
