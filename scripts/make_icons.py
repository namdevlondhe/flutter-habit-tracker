#!/usr/bin/env python3
"""Renders the app icon in every size the platforms need.

The glyph comes from the adaptive icon's vector drawable, so Android 8+,
older Android versions and the web all show the same icon. Needs Google
Chrome (headless, to draw the SVG) and Pillow.

    python3 scripts/make_icons.py
"""

import pathlib
import re
import shutil
import subprocess
import tempfile

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"
GREEN = "#2E7D32"
SIZE = 1024


def glyph() -> str:
    """The adaptive icon's foreground paths as SVG."""
    xml = (RES / "drawable/ic_launcher_foreground.xml").read_text()
    paths = []
    for attrs in re.findall(r"<path(.*?)/>", xml, re.S):
        a = dict(re.findall(r'android:(\w+)="([^"]*)"', attrs))
        color = lambda argb: "#" + argb[-6:]  # noqa: E731 (#AARRGGBB to #RRGGBB)
        style = (
            f'fill="none" stroke="{color(a["strokeColor"])}" stroke-width="{a["strokeWidth"]}" '
            f'stroke-linecap="{a.get("strokeLineCap", "butt")}" stroke-linejoin="{a.get("strokeLineJoin", "miter")}"'
            if "strokeColor" in a
            else f'fill="{color(a["fillColor"])}"'
        )
        paths.append(f'<path {style} d="{a["pathData"]}"/>')
    return "".join(paths)


def svg(shape: str) -> str:
    """The glyph on a green background, in the adaptive icon's 108 grid.

    shape is "full" (edge to edge, for maskable icons), "round" (a circle)
    or "rounded" (a rounded square).
    """
    if shape == "full":
        background = f'<rect width="108" height="108" fill="{GREEN}"/>'
        transform = ""
    else:
        # Legacy icons show the 72 dp middle of the adaptive canvas.
        background = (
            f'<circle cx="54" cy="54" r="52" fill="{GREEN}"/>'
            if shape == "round"
            else f'<rect x="2" y="2" width="104" height="104" rx="24" fill="{GREEN}"/>'
        )
        transform = ' transform="translate(54 54) scale(1.4) translate(-54 -54)"'
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 108 108" width="{SIZE}" height="{SIZE}">'
        f"{background}<g{transform}>{glyph()}</g></svg>"
    )


def render(shape: str, work: pathlib.Path) -> Image.Image:
    source = work / f"{shape}.svg"
    source.write_text(svg(shape))
    target = work / f"{shape}.png"
    chrome = shutil.which("google-chrome") or shutil.which("chromium")
    subprocess.run(
        [
            chrome,
            "--headless=new",
            "--disable-gpu",
            "--hide-scrollbars",
            "--default-background-color=00000000",
            f"--window-size={SIZE},{SIZE}",
            f"--screenshot={target}",
            source.as_uri(),
        ],
        check=True,
        capture_output=True,
    )
    return Image.open(target).convert("RGBA")


def save(image: Image.Image, size: int, path: pathlib.Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image.resize((size, size), Image.LANCZOS).save(path, optimize=True)
    print(path.relative_to(ROOT))


def main() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        work = pathlib.Path(tmp)
        full, round_, rounded = (render(s, work) for s in ("full", "round", "rounded"))

    # Android 7 and older (8+ uses mipmap-anydpi-v26/ic_launcher.xml).
    for density, size in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        save(round_, size, RES / f"mipmap-{density}/ic_launcher.png")

    web = ROOT / "web"
    save(rounded, 64, web / "favicon.png")
    save(rounded, 192, web / "icons/Icon-192.png")
    save(rounded, 512, web / "icons/Icon-512.png")
    save(full, 192, web / "icons/Icon-maskable-192.png")
    save(full, 512, web / "icons/Icon-maskable-512.png")


if __name__ == "__main__":
    main()
