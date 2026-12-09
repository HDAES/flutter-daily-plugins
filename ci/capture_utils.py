"""Shared helpers for real Flutter browser captures and source cards."""
from html import escape
from pathlib import Path
import subprocess
from pygments import highlight
from pygments.formatters import HtmlFormatter
from pygments.lexers import DartLexer

def code_card(browser, *, title, day, code, out):
    formatter = HtmlFormatter(style="monokai", cssclass="highlight")
    markup = highlight(code, DartLexer(), formatter)
    html = f"""<!doctype html><meta charset="utf-8">
    <style>
    *{{box-sizing:border-box}}
    body{{margin:0;background:#101827;color:#edf4ff;font-family:'Noto Sans CJK SC',sans-serif}}
    main{{width:1080px;min-height:1350px;padding:64px;display:flex;flex-direction:column}}
    small{{font-size:24px;color:#73baff;letter-spacing:3px}}
    h1{{font-size:48px;margin:28px 0 12px;line-height:1.4}}
    p{{font-size:25px;color:#adc1d8;margin:0 0 40px}}
    section{{background:#272822;border:1px solid #435268;border-radius:22px;padding:28px}}
    pre{{margin:0;white-space:pre-wrap;overflow-wrap:anywhere;font:25px/1.5 'DejaVu Sans Mono',monospace}}
    footer{{margin-top:auto;padding-top:42px;color:#adc1d8;font-size:24px}}
    {formatter.get_style_defs('.highlight')}
    </style>
    <main><small>FLUTTER DAILY TIPS / DAY {escape(day)}</small>
    <h1>{escape(title)}</h1><p>Flutter · Dart · 实用开发技巧</p>
    <section>{markup}</section><footer>HDAES / flutter-daily-plugins</footer></main>"""
    page = browser.new_page(viewport={"width":1080,"height":1350}, device_scale_factor=1)
    try:
        page.set_content(html)
        page.evaluate("document.fonts.ready")
        page.screenshot(path=str(out), full_page=True)
    finally:
        page.close()

def encode_video(frames: Path, out: Path, fps: int = 12):
    pattern = str(frames / "%05d.png")
    def ffmpeg(*args):
        subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y",
                        *map(str, args)], check=True)
    ffmpeg("-framerate", fps, "-i", pattern, "-c:v", "libx264", "-pix_fmt",
           "yuv420p", "-crf", 20, "-movflags", "+faststart", out / "demo.mp4")
    ffmpeg("-i", out / "demo.mp4", "-vf",
           "fps=12,scale=540:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128[p];[b][p]paletteuse=dither=bayer",
           "-loop", 0, out / "demo.gif")
