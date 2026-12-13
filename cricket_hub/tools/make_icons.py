#!/usr/bin/env python3
"""One logo PNG in, every icon this project ships out.

Source of truth: `assets/branding/logo_source.png` — the client's artwork, the
teal ring with the orange dot on a white page. Everything else is generated
from it:

    assets/images/logo.png                     splash screen (in-app)
    android/.../drawable-nodpi/launch_logo.png native launch window (Android < 12)
    android/.../drawable-nodpi/splash_icon.png system splash (Android 12+)
    android/.../mipmap-*/ic_launcher.png       Android launcher, 5 densities
    android/.../drawable-*/ic_launcher_foreground.png   Android 8+ adaptive
    ios/.../AppIcon.appiconset/*.png           iOS, 15 sizes, no alpha
    macos/.../AppIcon.appiconset/*.png         macOS, 7 sizes
    windows/runner/resources/app_icon.ico      Windows
    web/icons/*, web/favicon.png               PWA + browser tab
    docs/branding/logo_sizes.png               preview sheet of all of the above

White is removed by un-premultiplying it out of every pixel, so the
anti-aliased edge of the ring stays smooth instead of getting a pale halo.

    python3 tools/make_icons.py            # write everything
    python3 tools/make_icons.py --check    # report only, touch nothing

Margins
-------
The mark is not round: the orange dot sticks out past the ring at the top
right. Sizing it by its bounding box put that dot in the corner of the tile,
which is exactly where a round launcher mask cuts. So every masked icon is
sized by a circle that holds the whole mark instead, and that circle is kept
inside the platform's safe zone (see `FILL`): no launcher shape can reach the
mark. The circle is centred half way between the mark's outline and its
visual weight (`BALANCE`), so the ring does not look pushed into a corner by
the dot.

Launcher style
--------------
`STYLE = "original"` (the one in use) keeps the artwork exactly as designed:
teal ring and orange dot on a white tile, the same look as the splash screen.
`STYLE = "on_teal"` draws the ring in white on the brand teal (#006B5C)
instead, which stands out more on a light wallpaper. Both are generated from
the same file; switching is one line, or `--style on_teal` for a one-off. The
splash screens always use the original artwork on white.
"""
from __future__ import annotations

import argparse
import pathlib
import re
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCE = ROOT / "assets/branding/logo_source.png"

ANDROID = ROOT / "android/app/src/main/res"
IOS = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
MACOS = ROOT / "macos/Runner/Assets.xcassets/AppIcon.appiconset"
WINDOWS = ROOT / "windows/runner/resources/app_icon.ico"
WEB = ROOT / "web"
PREVIEW = ROOT / "docs/branding/logo_sizes.png"
ADAPTIVE_BACKGROUND = ANDROID / "values/ic_launcher_background.xml"

WHITE = (255, 255, 255)
DEEP = (0, 107, 92)      # AppTheme.primary
TEAL_HUE = 173.0

STYLE = "original"       # "original" or "on_teal"

# Android legacy launcher icons (pre-API 26), in px.
LEGACY = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
# Adaptive foreground: a 108dp canvas of which the launcher shows the middle
# 72dp, cut to its own shape.
ADAPTIVE = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}

# Diameter of the circle that holds the mark, as a fraction of the canvas. The
# platform limit is in the comment; each value stays under it so there is
# clear air between the mark and the mask.
FILL = {
    "adaptive": 0.56,      # limit 0.61 — the 66dp safe circle of the 108dp canvas
    "splash_v31": 0.52,    # limit 0.66 — Android 12 shows a circle 2/3 of the icon;
                           # 0.52 is also the size the in-app splash draws it
    "legacy": 0.80,        # square tile, never masked
    "ios": 0.76,           # iOS rounds the corners (about 22% radius)
    "web": 0.80,           # shown as-is
    "web_maskable": 0.66,  # limit 0.80 — W3C maskable safe zone
    "favicon": 0.90,       # 32px, needs every pixel it can get
    "desktop": 0.76,       # inside the rounded tile on macOS / Windows
}

# Where that circle is centred: 0 = on the mark's outline (the smallest
# possible circle, but the dot drags the ring off centre), 1 = on the mark's
# visual weight (ring centred, dot close to the edge).
BALANCE = 0.5

MACOS_SIZES = (16, 32, 64, 128, 256, 512, 1024)
MACOS_TILE = 0.82          # tile inside the canvas, like other Dock icons
WINDOWS_SIZES = (16, 24, 32, 48, 64, 256)
TILE_RADIUS = 0.2237       # corner radius of the rounded tile


def strip_white(image: Image.Image) -> Image.Image:
    """White background -> transparent, without a halo.

    A pixel that is a blend of colour C and white is  P = a*C + (1-a)*255.
    Taking a = 1 - min(P)/255 recovers the coverage, and C = (P-(1-a)*255)/a
    recovers the original colour. Round-tripping that over white is exact,
    which is what keeps the edges smooth.
    """
    rgb = np.asarray(image.convert("RGB")).astype(np.float32)
    alpha = 1.0 - rgb.min(axis=2) / 255.0
    alpha[alpha < 0.02] = 0.0                      # kill paper noise
    safe = np.where(alpha > 0, alpha, 1.0)
    colour = (rgb - (1.0 - alpha)[..., None] * 255.0) / safe[..., None]
    out = np.dstack([np.clip(colour, 0, 255), alpha * 255.0]).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def whiten_ring(art: Image.Image) -> Image.Image:
    """Turn the teal ring white, keep the orange dot exactly as it is."""
    px = np.asarray(art).astype(np.float32)
    rgb, alpha = px[..., :3], px[..., 3:] / 255.0
    m = rgb / 255.0
    mx, mn = m.max(axis=2), m.min(axis=2)
    delta = mx - mn
    r, g, b = m[..., 0], m[..., 1], m[..., 2]

    hue = np.zeros_like(mx)
    valid = delta > 1e-6
    idx = (mx == r) & valid
    hue[idx] = (60 * ((g[idx] - b[idx]) / delta[idx])) % 360
    idx = (mx == g) & valid
    hue[idx] = 60 * ((b[idx] - r[idx]) / delta[idx]) + 120
    idx = (mx == b) & valid
    hue[idx] = 60 * ((r[idx] - g[idx]) / delta[idx]) + 240
    sat = np.where(mx > 1e-6, delta / np.maximum(mx, 1e-6), 0)

    teal = (np.abs(((hue - TEAL_HUE + 180) % 360) - 180) < 28) & (sat > 0.25)
    rgb[teal] = 255.0
    return Image.fromarray(np.dstack([rgb, alpha * 255.0]).astype(np.uint8), "RGBA")


def square_master(art: Image.Image) -> Image.Image:
    """Crop to the artwork and pad it back to a transparent square."""
    bbox = art.split()[-1].point(lambda v: 255 if v > 12 else 0).getbbox()
    if bbox is None:
        raise SystemExit("source image looks blank — nothing to cut out")
    art = art.crop(bbox)
    side = max(art.size)
    pad = int(side * 0.04)
    canvas = Image.new("RGBA", (side + 2 * pad, side + 2 * pad), (0, 0, 0, 0))
    canvas.paste(art, ((canvas.width - art.width) // 2,
                       (canvas.height - art.height) // 2))
    return canvas


def holding_circle(art: Image.Image) -> tuple[float, float, float]:
    """Centre and radius of the circle the mark is framed by.

    Starts from the smallest circle that holds every visible pixel
    (Bădoiu–Clarkson: keep stepping towards the farthest point with a
    shrinking step), moves its centre `BALANCE` of the way to the mark's
    centre of mass, then widens it until it holds every pixel again.
    """
    alpha = np.asarray(art.split()[-1]).astype(np.float64)
    ys, xs = np.nonzero(alpha > 12)
    if xs.size == 0:
        raise SystemExit("source image looks blank — nothing to cut out")
    points = np.column_stack([xs, ys]).astype(np.float64) + 0.5
    centre = points.mean(axis=0)
    for step in range(1, 2000):
        far = points[np.argmax(((points - centre) ** 2).sum(axis=1))]
        centre += (far - centre) / (step + 1)

    weight = alpha[ys, xs]
    mass = (points * weight[:, None]).sum(axis=0) / weight.sum()
    centre += BALANCE * (mass - centre)
    radius = float(np.sqrt(((points - centre) ** 2).sum(axis=1).max())) + 0.5
    return float(centre[0]), float(centre[1]), radius


def circle_master(art: Image.Image) -> Image.Image:
    """A transparent square whose inscribed circle holds the whole mark.

    Scaling this square to `fill` of an icon puts the mark inside a centred
    circle of that diameter — the shape every launcher mask respects.
    """
    cx, cy, radius = holding_circle(art)
    side = int(np.ceil(radius * 2))
    left, top = int(round(cx - side / 2)), int(round(cy - side / 2))
    canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    canvas.paste(art, (-left, -top))
    return canvas


def render(master: Image.Image, size: int, fill: float,
           background: tuple[int, int, int] | None) -> Image.Image:
    """Place the mark at `fill` of a `size` square, on a solid or no background."""
    inner = max(1, int(round(size * fill)))
    mark = master.resize((inner, inner), Image.LANCZOS)
    canvas = (Image.new("RGBA", (size, size), (0, 0, 0, 0)) if background is None
              else Image.new("RGBA", (size, size), background + (255,)))
    canvas.alpha_composite(mark, ((size - inner) // 2, (size - inner) // 2))
    return canvas


def shape_mask(size: int, radius: float) -> Image.Image:
    """Anti-aliased rounded square; `radius` 0.5 is a circle."""
    big = size * 4
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (0, 0, big - 1, big - 1), radius=int(big * radius), fill=255)
    return mask.resize((size, size), Image.LANCZOS)


def rounded_tile(master: Image.Image, size: int, tile: float, fill: float,
                 background: tuple[int, int, int]) -> Image.Image:
    """Desktop icon: the mark on a rounded tile, transparent outside it."""
    side = max(1, int(round(size * tile)))
    face = render(master, side, fill, background)
    face.putalpha(shape_mask(side, TILE_RADIUS))
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.alpha_composite(face, ((size - side) // 2, (size - side) // 2))
    return canvas


def save(image: Image.Image, path: pathlib.Path, dry: bool, **options) -> None:
    if dry:
        print(f"  ~ {path.relative_to(ROOT)}  {image.width}x{image.height}")
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, **options)
    print(f"  ✓ {path.relative_to(ROOT)}  {image.width}x{image.height}")


def set_adaptive_background(colour: tuple[int, int, int], dry: bool) -> None:
    """Keep the adaptive icon's background layer in step with the tile colour.

    The foreground PNG is transparent, so a white ring (`on_teal`) on the
    white background the XML declared would be an empty white icon.
    """
    value = "#%02X%02X%02X" % colour
    text = ADAPTIVE_BACKGROUND.read_text(encoding="utf-8")
    updated = re.sub(r'(<color name="ic_launcher_background">)#[0-9A-Fa-f]{6}',
                     rf"\g<1>{value}", text)
    if not dry and updated != text:
        ADAPTIVE_BACKGROUND.write_text(updated, encoding="utf-8")
    print(f"  {'~' if dry else '✓'} {ADAPTIVE_BACKGROUND.relative_to(ROOT)}  {value}")


def preview_sheet(adaptive: Image.Image, tile_bg: tuple[int, int, int],
                  splash: Image.Image, ios: Image.Image, maskable: Image.Image,
                  desktop: Image.Image) -> Image.Image:
    """How the icons look once each platform has cut them to shape."""
    cell, gap, top = 200, 36, 64
    wallpapers = ((236, 239, 244), (52, 73, 102), (24, 26, 32))
    shapes = (("circle", 0.5), ("squircle", 0.30), ("rounded", 0.12))

    def middle(image: Image.Image, background: tuple[int, int, int]) -> Image.Image:
        # Android shows the middle two thirds of an adaptive icon (72 of
        # 108dp) and of a splash icon (192 of 288dp); the rest is bleed.
        edge = image.width // 6
        flat = Image.new("RGBA", image.size, background + (255,))
        flat.alpha_composite(image)
        return flat.crop((edge, edge, image.width - edge, image.height - edge))

    shown = middle(adaptive, tile_bg)

    def cut(image: Image.Image, size: int, radius: float) -> Image.Image:
        out = image.convert("RGBA").resize((size, size), Image.LANCZOS)
        out.putalpha(shape_mask(size, radius))
        return out

    columns = len(shapes) + 1
    width = gap + columns * (cell + gap)
    row = cell + 2 * gap
    sheet = Image.new("RGB", (width, top + (len(wallpapers) + 1) * row + 20),
                      (250, 250, 250))
    draw = ImageDraw.Draw(sheet)
    title = ImageFont.load_default(22)
    label = ImageFont.load_default(15)
    draw.text((gap, 20), "CricketHub - app icon as each platform shows it",
              fill=(20, 24, 28), font=title)

    for line, wallpaper in enumerate(wallpapers):
        y = top + line * row
        draw.rectangle((0, y, width, y + row), fill=wallpaper)
        ink = (20, 24, 28) if sum(wallpaper) > 380 else (235, 238, 242)
        for col, (name, radius) in enumerate(shapes):
            icon = cut(shown, cell, radius)
            x = gap + col * (cell + gap)
            sheet.paste(icon, (x, y + gap // 2), icon)
            draw.text((x, y + gap // 2 + cell + 6), f"Android - {name}",
                      fill=ink, font=label)
        # The same icon at the size it has on a home screen.
        x = gap + len(shapes) * (cell + gap)
        for col, size in enumerate((96, 48)):
            small = cut(shown, size, 0.5)
            sheet.paste(small, (x + col * 116, y + gap // 2 + cell - size), small)
        draw.text((x, y + gap // 2 + cell + 6), "96 px / 48 px", fill=ink, font=label)

    y = top + len(wallpapers) * row
    others = (
        ("Android 12+ launch", middle(splash, WHITE), 0.5),
        ("iOS", ios, TILE_RADIUS),
        ("Web (maskable)", maskable, 0.5),
        ("macOS / Windows", desktop, 0.0),
    )
    for col, (name, image, radius) in enumerate(others):
        x = gap + col * (cell + gap)
        base = Image.new("RGBA", image.size, WHITE + (255,))
        if name.startswith("macOS"):
            base = Image.new("RGBA", image.size, (226, 230, 236, 255))
        base.alpha_composite(image.convert("RGBA"))
        icon = cut(base, cell, radius)
        sheet.paste(icon, (x, y + gap // 2), icon)
        if radius:
            draw.rounded_rectangle((x, y + gap // 2, x + cell - 1, y + gap // 2 + cell - 1),
                                   radius=int(cell * radius), outline=(205, 210, 216))
        draw.text((x, y + gap // 2 + cell + 6), name, fill=(20, 24, 28), font=label)
    return sheet


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description="Generate every app icon from one PNG.")
    parser.add_argument("--source", default=str(SOURCE))
    parser.add_argument("--check", action="store_true", help="report only")
    parser.add_argument("--style", choices=["original", "on_teal"], default=STYLE)
    args = parser.parse_args(argv[1:])

    source = pathlib.Path(args.source)
    if not source.exists():
        print(f"Source not found: {source}")
        return 2

    dry = args.check
    art = strip_white(Image.open(source))

    # Two masters from one artwork:
    #   splash — exactly as the designer drew it (teal ring, orange dot)
    #   icon   — same shape, ring recoloured white when the tile is teal,
    #            framed by a circle so no mask can reach it
    splash_master = square_master(art)
    icon_master = circle_master(whiten_ring(art) if args.style == "on_teal" else art)
    tile_bg = DEEP if args.style == "on_teal" else WHITE
    print(f"Master: {icon_master.width}x{icon_master.height}   "
          f"launcher style: {args.style}\n")

    # 1. In-app asset (splash screen) + native launch window. Nothing masks
    #    these two, so they keep the tight bounding-box framing.
    save(render(splash_master, 512, 1.0, None), ROOT / "assets/images/logo.png", dry)
    save(render(splash_master, 384, 0.92, None),
         ANDROID / "drawable-nodpi/launch_logo.png", dry)
    #    Android 12+ draws its own splash and shows only a circle two thirds
    #    the width of the icon, so that one gets the padded framing.
    splash_v31 = render(circle_master(art), 576, FILL["splash_v31"], None)
    save(splash_v31, ANDROID / "drawable-nodpi/splash_icon.png", dry)

    # 2. Android legacy icons — the tile fills the square edge to edge, so the
    #    launcher's own mask never leaves a bare corner.
    print("Android launcher (legacy):")
    for density, size in LEGACY.items():
        icon = render(icon_master, size, FILL["legacy"], tile_bg).convert("RGB")
        save(icon, ANDROID / f"mipmap-{density}/ic_launcher.png", dry)

    # 3. Android 8+ adaptive icon: the same artwork as the foreground, on the
    #    background colour declared in ic_launcher_background.xml.
    print("Android adaptive foreground:")
    adaptive = None
    for density, size in ADAPTIVE.items():
        adaptive = render(icon_master, size, FILL["adaptive"], None)
        save(adaptive, ANDROID / f"drawable-{density}/ic_launcher_foreground.png", dry)
    set_adaptive_background(tile_bg, dry)

    # 4. iOS — App Store rejects icons with an alpha channel, so flatten it.
    print("iOS AppIcon:")
    for path in sorted(IOS.glob("Icon-App-*.png")):
        stem = path.stem                      # Icon-App-1024x1024@1x
        dims, scale = stem.replace("Icon-App-", "").split("@")
        size = int(round(float(dims.split("x")[0]) * int(scale.replace("x", ""))))
        icon = render(icon_master, size, FILL["ios"], tile_bg).convert("RGB")
        save(icon, path, dry)

    # 5. Desktop — a rounded tile, because neither system rounds it for us.
    print("macOS / Windows:")
    for size in MACOS_SIZES:
        save(rounded_tile(icon_master, size, MACOS_TILE, FILL["desktop"], tile_bg),
             MACOS / f"app_icon_{size}.png", dry)
    frames = [rounded_tile(icon_master, size, 1.0, FILL["desktop"], tile_bg)
              for size in sorted(WINDOWS_SIZES, reverse=True)]
    save(frames[0], WINDOWS, dry, format="ICO", append_images=frames[1:],
         sizes=[(frame.width, frame.height) for frame in frames])

    # 6. Web / PWA.
    print("Web:")
    for size in (192, 512):
        save(render(icon_master, size, FILL["web"], tile_bg).convert("RGB"),
             WEB / f"icons/Icon-{size}.png", dry)
        save(render(icon_master, size, FILL["web_maskable"], tile_bg).convert("RGB"),
             WEB / f"icons/Icon-maskable-{size}.png", dry)
    save(render(icon_master, 32, FILL["favicon"], tile_bg).convert("RGB"),
         WEB / "favicon.png", dry)

    # 7. One sheet to look at instead of installing the app five times.
    print("Preview:")
    sheet = preview_sheet(
        adaptive, tile_bg, splash_v31,
        render(icon_master, 512, FILL["ios"], tile_bg),
        render(icon_master, 512, FILL["web_maskable"], tile_bg),
        rounded_tile(icon_master, 512, MACOS_TILE, FILL["desktop"], tile_bg))
    save(sheet, PREVIEW, dry)

    print("\nDone. Rebuild for the launcher icon to change "
          "(`flutter clean` first — Android caches mipmaps).")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
