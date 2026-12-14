"""Render the approved Zed VPN glass-Z artwork for desktop and Android icons.

Source of truth: design/brand/app-icon-blue.png. Outputs include Windows ICO,
Linux tray/application PNGs, and Android launcher mipmaps. Run with Pillow:
`python3 scripts/render_brand_icons.py --android`.
"""

from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image

REPO = Path(__file__).resolve().parent.parent
# The approved Zed VPN glass-Z artwork is the single icon source for all targets.
SRC = REPO / "design" / "brand" / "app-icon-blue.png"
# Pass --android to regenerate all Android density variants from this source.
WITH_ANDROID = "--android" in sys.argv


def render(size: int) -> Image.Image:
    """The tile at `size` px — exact artwork, LANCZOS resample."""
    return Image.open(SRC).convert("RGBA").resize((size, size), Image.LANCZOS)


def write_ico(path: Path, sizes: list[int]) -> None:
    # v4.41: the v4.39 `sizes=[…] + append_images` form silently collapsed
    # to a single 16 px directory entry (Pillow keeps `sizes` authoritative
    # and drops the appended frames). Base = the LARGEST frame with the
    # smaller ones appended, no `sizes` kwarg — a true multi-frame ICO.
    frames = sorted((render(s) for s in sizes), key=lambda f: f.size[0])
    frames[-1].save(path, format="ICO", append_images=frames[:-1])


def main() -> int:
    if not SRC.is_file():
        print(f"FATAL: the app icon is missing: {SRC}", file=sys.stderr)
        return 1
    outputs: list[Path] = []

    p = REPO / "windows" / "runner" / "resources" / "tray_icon.ico"
    write_ico(p, [16, 24, 32, 48])
    outputs.append(p)

    p = REPO / "windows" / "runner" / "resources" / "app_icon.ico"
    write_ico(p, [16, 24, 32, 48, 64, 128, 256])
    outputs.append(p)

    p = REPO / "linux" / "packaging" / "zedvpn-tray.png"
    render(96).save(p, format="PNG")
    outputs.append(p)

    p = REPO / "linux" / "packaging" / "zedvpn-icon.png"
    render(256).save(p, format="PNG")
    outputs.append(p)

    for dpi, px in (() if not WITH_ANDROID else (("mdpi", 48), ("hdpi", 72), ("xhdpi", 96),
                    ("xxhdpi", 144), ("xxxhdpi", 192))):
        p = (REPO / "android" / "app" / "src" / "main" / "res"
             / f"mipmap-{dpi}" / "ic_launcher.png")
        render(px).save(p, format="PNG")
        outputs.append(p)

    for o in outputs:
        img = Image.open(o)
        corner = img.convert("RGBA").getpixel((0, 0))
        print(f"  {o.relative_to(REPO)}  {img.size} {img.mode} corner={corner}")
    print(f"render_brand_icons: {len(outputs)} outputs regenerated from {SRC.name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
