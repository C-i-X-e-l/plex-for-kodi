#!/usr/bin/env python3
"""
Deterministic Pillow asset generator for PM4K's Modern (Vertical) UI & 5 Modern Skins.

Generates:
  - Anti-aliased rounded diffuse masks (poster, square, 16:9, detail poster, cover art)
  - Smooth cinematic scrims (spotlight vignette, top/bottom OSD scrims, sidebar scrim)
  - Per-skin 9-slice panels, gradient focus borders + outer halos, active sidebar pills,
    squircle/pill OSD buttons, gradient timeline tracks/fills/thumbs, info cards, chips,
    and dialog panels under resources/skins/Main/media/script.plex/modern/.

Run with the repo venv:
    .venv\\Scripts\\python.exe scripts\\generate_modern_assets.py
"""
from __future__ import annotations

import math
import os
from pathlib import Path
from typing import Tuple

from PIL import Image, ImageChops, ImageDraw, ImageFilter

REPO_ROOT = Path(__file__).resolve().parent.parent
OUT_ROOT = REPO_ROOT / "resources" / "skins" / "Main" / "media" / "script.plex" / "modern"

RGBA = Tuple[int, int, int, int]
RGB = Tuple[int, int, int]


def hex_rgba(s: str) -> RGBA:
    """Parse AARRGGBB or RRGGBB hex string into (R, G, B, A)."""
    s = s.lstrip("#")
    if len(s) == 6:
        return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), 255)
    if len(s) == 8:
        a = int(s[0:2], 16)
        r = int(s[2:4], 16)
        g = int(s[4:6], 16)
        b = int(s[6:8], 16)
        return (r, g, b, a)
    raise ValueError(f"Invalid hex color: {s}")


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * max(0.0, min(1.0, t))


def lerp_rgba(c1: RGBA, c2: RGBA, t: float) -> RGBA:
    return (
        int(round(lerp(c1[0], c2[0], t))),
        int(round(lerp(c1[1], c2[1], t))),
        int(round(lerp(c1[2], c2[2], t))),
        int(round(lerp(c1[3], c2[3], t))),
    )


def make_linear_gradient(
    size: Tuple[int, int], c1: RGBA, c2: RGBA, angle_deg: float = 0.0
) -> Image.Image:
    """Create an RGBA image filled with a smooth linear gradient."""
    w, h = size
    rad = math.radians(angle_deg)
    dx = math.cos(rad)
    dy = math.sin(rad)

    # Project corners to normalize t into [0, 1]
    corners = [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)]
    projs = [x * dx + y * dy for x, y in corners]
    pmin, pmax = min(projs), max(projs)
    span = max(pmax - pmin, 1e-6)

    img = Image.new("RGBA", (w, h))
    px = img.load()
    for y in range(h):
        for x in range(w):
            t = (x * dx + y * dy - pmin) / span
            px[x, y] = lerp_rgba(c1, c2, t)
    return img


def rounded_rect_mask(size: Tuple[int, int], radius: int, inset: int = 0, ss: int = 2) -> Image.Image:
    """Create an anti-aliased grayscale ('L') rounded rectangle mask using supersampling."""
    w, h = size
    sw, sh = w * ss, h * ss
    si = inset * ss
    sr = max(0, radius * ss)
    mask = Image.new("L", (sw, sh), 0)
    draw = ImageDraw.Draw(mask)
    box = [si, si, sw - 1 - si, sh - 1 - si]
    if sr > 0:
        draw.rounded_rectangle(box, radius=sr, fill=255)
    else:
        draw.rectangle(box, fill=255)
    if ss > 1:
        mask = mask.resize((w, h), Image.Resampling.LANCZOS)
    return mask


def rounded_ring_mask(
    size: Tuple[int, int], radius: int, stroke: float, inset: int = 0, ss: int = 2
) -> Image.Image:
    """Create an anti-aliased rounded rectangle border ring mask."""
    w, h = size
    sw, sh = w * ss, h * ss
    si = inset * ss
    sr = max(0, radius * ss)
    st = max(1, int(round(stroke * ss)))
    outer = Image.new("L", (sw, sh), 0)
    ImageDraw.Draw(outer).rounded_rectangle(
        [si, si, sw - 1 - si, sh - 1 - si], radius=sr, fill=255
    )
    inner = Image.new("L", (sw, sh), 0)
    inner_r = max(0, sr - st)
    ImageDraw.Draw(inner).rounded_rectangle(
        [si + st, si + st, sw - 1 - si - st, sh - 1 - si - st], radius=inner_r, fill=255
    )
    ring = ImageChops.subtract(outer, inner)
    if ss > 1:
        ring = ring.resize((w, h), Image.Resampling.LANCZOS)
    return ring


def apply_alpha_mask(img: Image.Image, mask: Image.Image) -> Image.Image:
    """Multiply img's alpha channel by grayscale mask."""
    out = img.copy()
    r, g, b, a = out.split()
    new_a = ImageChops.multiply(a, mask)
    out.putalpha(new_a)
    return out


def save_png(img: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, "PNG", optimize=True)


# ---------------------------------------------------------------------------
# Shared masks & scrims
# ---------------------------------------------------------------------------

def generate_masks() -> None:
    masks_dir = OUT_ROOT / "masks"
    # Kodi diffuse masks are white RGB + rounded alpha channel
    specs = [
        ("poster", (244, 361), (8, 14, 18)),
        ("square", (244, 244), (8, 14, 18)),
        ("ar16x9", (532, 299), (8, 14, 18)),
        ("detail-poster", (347, 518), (8, 14, 18)),
        ("coverart", (160, 240), (10,)),
    ]
    for prefix, size, radii in specs:
        for r in radii:
            alpha = rounded_rect_mask(size, radius=r, inset=0, ss=2)
            img = Image.new("RGBA", size, (255, 255, 255, 255))
            img.putalpha(alpha)
            save_png(img, masks_dir / f"{prefix}-r{r}.png")


def generate_scrims() -> None:
    scrims_dir = OUT_ROOT / "scrims"

    # Spotlight vignette scrim: white RGB tinted via colordiffuse in XML (default black/skin scrim)
    # Drawn at 480x270 (16:9) so Kodi stretches smoothly across 1920x1080 with tiny disk footprint.
    w, h = 480, 270
    scrim = Image.new("RGBA", (w, h), (255, 255, 255, 0))
    px = scrim.load()
    for y in range(h):
        ny = y / float(h - 1)
        # Bottom ramp starting around y=0.42 up to strong opacity at bottom
        bottom_a = max(0.0, min(1.0, (ny - 0.36) / 0.56)) ** 1.35 * 0.92
        # Subtle top edge fade for legibility
        top_a = max(0.0, (0.14 - ny) / 0.14) * 0.32
        for x in range(w):
            nx = x / float(w - 1)
            # Left editorial scrim for sidebar & spotlight text
            left_a = max(0.0, (0.62 - nx) / 0.62) ** 1.45 * 0.86
            # Blend alpha naturally: 1 - (1-a1)(1-a2)(1-a3)
            combined = 1.0 - (1.0 - bottom_a) * (1.0 - left_a) * (1.0 - top_a)
            # Slight base tint so bright fanart stays readable
            combined = max(combined, 0.18)
            px[x, y] = (255, 255, 255, int(round(min(1.0, combined) * 255)))
    save_png(scrim, scrims_dir / "spotlight-scrim.png")

    # Top vertical scrim (64x220)
    top_img = Image.new("RGBA", (16, 220))
    tpx = top_img.load()
    for y in range(220):
        t = y / 219.0
        a = int(round(((1.0 - t) ** 1.6) * 215))
        for x in range(16):
            tpx[x, y] = (255, 255, 255, a)
    save_png(top_img, scrims_dir / "top-scrim.png")

    # Bottom vertical scrim (16x360)
    bot_img = Image.new("RGBA", (16, 360))
    bpx = bot_img.load()
    for y in range(360):
        t = y / 359.0
        a = int(round((t ** 1.55) * 238))
        for x in range(16):
            bpx[x, y] = (255, 255, 255, a)
    save_png(bot_img, scrims_dir / "bottom-scrim.png")

    # Sidebar left-to-right scrim (380x16)
    side_img = Image.new("RGBA", (380, 16))
    spx = side_img.load()
    for x in range(380):
        t = x / 379.0
        a = int(round(((1.0 - t) ** 1.4) * 215))
        for y in range(16):
            spx[x, y] = (255, 255, 255, a)
    save_png(side_img, scrims_dir / "sidebar-scrim.png")


# ---------------------------------------------------------------------------
# Per-skin 9-slice & chrome asset builders
# ---------------------------------------------------------------------------

SKIN_SPECS = {
    "solaris": {
        "card_radius": 18,
        "panel_radius": 26,
        "osd_radius": 26,
        "focus_grad": ("FF5EEAD4", "FFFFC65C"),
        "glow_grad": ("CC4DD0C5", "B8FFB74D"),
        "focus_stroke": 5.0,
        "sidebar_grad": ("EE132834", "E40A1821"),
        "sidebar_border": "66F0A442",
        "sidebar_style": "solaris_gradient_pill",
        "sidebar_active_grad": ("FF4DD0C5", "FFFFB74D"),
        "sidebar_selected": "484DD0C5",
        "osd_grad": ("EB132834", "E00A1821"),
        "osd_border": "6BF0A442",
        "osd_glass": False,
        "osd_btn_focus": ("FF4DD0C5", "FFFFB74D"),
        "osd_btn_idle": "36234454",
        "timeline_grad": ("FF4DD0C5", "FFFFB74D"),
        "timeline_track": "50D0E4EC",
        "timeline_thumb": "FFFFD27A",
        "timeline_thumb_glow": "99F0A442",
        "chip_focus": ("FF4DD0C5", "FFFFB74D"),
        "chip_selected": "484DD0C5",
        "chip_idle": "B4132834",
        "dialog_grad": ("F2132834", "F00A161D"),
        "dialog_border": "5CF0A442",
        "floating_sidebar": True,
        "floating_osd": True,
    },
    "ambient-chroma": {
        "card_radius": 14,
        "panel_radius": 22,
        "osd_radius": 24,
        "focus_grad": ("FFFFE68F", "FFFFA524"),
        "glow_grad": ("D0FFCA5A", "BCFF9418"),
        "focus_stroke": 5.0,
        "sidebar_grad": ("EE142732", "E40D1B24"),
        "sidebar_border": "5A70C4D4",
        "sidebar_style": "amber_pill",
        "sidebar_active_grad": ("FFFFC45E", "FFE08E2C"),
        "sidebar_selected": "44F0A442",
        "osd_grad": ("EB142834", "E00E1D27"),
        "osd_border": "547CC7D6",
        "osd_glass": False,
        "osd_btn_focus": ("FFFFC45E", "FFE08E2C"),
        "osd_btn_idle": "36254252",
        "timeline_grad": ("FFE08E2C", "FFFFCA6B"),
        "timeline_track": "4CD0E4EC",
        "timeline_thumb": "FFFFBE55",
        "timeline_thumb_glow": "96F0A442",
        "chip_focus": ("FFFFC45E", "FFE08E2C"),
        "chip_selected": "44F0A442",
        "chip_idle": "B4142732",
        "dialog_grad": ("F2142732", "F00A161D"),
        "dialog_border": "5270C4D4",
        "floating_sidebar": True,
        "floating_osd": True,
    },
    "cinema-noir": {
        "card_radius": 8,
        "panel_radius": 10,
        "osd_radius": 10,
        "focus_grad": ("FFFFDF6B", "FFE59A10"),
        "glow_grad": ("B8FFD04A", "A0E5940A"),
        "focus_stroke": 4.5,
        "sidebar_grad": ("F5060608", "F8020203"),
        "sidebar_border": "4CE5A00D",
        "sidebar_style": "gold_left_bar",
        "sidebar_active_grad": ("4CE5A00D", "26E5A00D"),
        "sidebar_selected": "26E5A00D",
        "osd_grad": ("EB070709", "F5020203"),
        "osd_border": "5CE5A00D",
        "osd_glass": False,
        "osd_btn_focus": ("52E5A00D", "30C78008"),
        "osd_btn_idle": "2A202024",
        "timeline_grad": ("FFC68107", "FFFFD257"),
        "timeline_track": "44F7F4EE",
        "timeline_thumb": "FFFFD566",
        "timeline_thumb_glow": "90E5A00D",
        "chip_focus": ("FFFFD257", "FFC68107"),
        "chip_selected": "40E5A00D",
        "chip_idle": "CC0A0A0C",
        "dialog_grad": ("F60A0A0C", "F8020203"),
        "dialog_border": "5CE5A00D",
        "floating_sidebar": False,
        "floating_osd": False,
    },
    "neon-horizon": {
        "card_radius": 14,
        "panel_radius": 22,
        "osd_radius": 24,
        "focus_grad": ("FFFF8A52", "FFFF3B86"),
        "glow_grad": ("CCFF7A45", "C0FF2F7A"),
        "focus_stroke": 5.0,
        "sidebar_grad": ("D41A122B", "C60E0A19"),
        "sidebar_border": "66FF6F4A",
        "sidebar_style": "neon_gradient_pill",
        "sidebar_active_grad": ("FFFF7A45", "FFFF2F7A"),
        "sidebar_selected": "44FF2F7A",
        "osd_grad": ("DC191129", "D00D0917"),
        "osd_border": "6BFF6F4A",
        "osd_glass": True,
        "osd_btn_focus": ("FFFF7A45", "FFFF2F7A"),
        "osd_btn_idle": "3B2A1E42",
        "timeline_grad": ("FFFF8C42", "FFFF2F7A"),
        "timeline_track": "4CEAD6E4",
        "timeline_thumb": "FFFF4D82",
        "timeline_thumb_glow": "A0FF2F7A",
        "chip_focus": ("FFFF7A45", "FFFF2F7A"),
        "chip_selected": "46FF6F4A",
        "chip_idle": "C0191128",
        "dialog_grad": ("EE171026", "EC0B0812"),
        "dialog_border": "62FF6F4A",
        "floating_sidebar": True,
        "floating_osd": True,
    },
    "liquid-glass": {
        "card_radius": 14,
        "panel_radius": 24,
        "osd_radius": 30,
        "focus_grad": ("FFFFFFFF", "FFD6E8FF"),
        "glow_grad": ("CCFFFFFF", "B89AC8FF"),
        "focus_stroke": 5.0,
        "sidebar_grad": ("B8242C3B", "9E121722"),
        "sidebar_border": "7AFFFFFF",
        "sidebar_style": "glass_orb",
        "sidebar_active_grad": ("F6FFFFFF", "E8E0EEFF"),
        "sidebar_selected": "3AFFFFFF",
        "osd_grad": ("C2222938", "AC10151F"),
        "osd_border": "70FFFFFF",
        "osd_glass": True,
        "osd_btn_focus": ("F6FFFFFF", "E6D8EAFF"),
        "osd_btn_idle": "36FFFFFF",
        "timeline_grad": ("FFFFFFFF", "FFD6E9FF"),
        "timeline_track": "4AE6ECF5",
        "timeline_thumb": "FFFFFFFF",
        "timeline_thumb_glow": "9EFFFFFF",
        "chip_focus": ("F6FFFFFF", "E6D6E9FF"),
        "chip_selected": "40FFFFFF",
        "chip_idle": "A61D2432",
        "dialog_grad": ("DF1B2230", "DA0E121B"),
        "dialog_border": "66FFFFFF",
        "floating_sidebar": True,
        "floating_osd": True,
    },
}


def build_panel_9slice(
    size: Tuple[int, int],
    radius: int,
    grad_top: RGBA,
    grad_bot: RGBA,
    border_color: RGBA,
    glass_sheen: bool = False,
    shadow_pad: int = 12,
    border_width: float = 1.6,
) -> Image.Image:
    """Render a 9-slice panel with soft outer shadow, gradient fill, optional specular glass sheen, and border."""
    w, h = size
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    # Drop shadow
    if shadow_pad > 0:
        shadow_mask = rounded_rect_mask((w, h), radius=radius + 2, inset=shadow_pad, ss=2)
        shadow = Image.new("RGBA", (w, h), (0, 0, 0, 115))
        shadow = apply_alpha_mask(shadow, shadow_mask)
        shadow = shadow.filter(ImageFilter.GaussianBlur(radius=max(3, shadow_pad // 2)))
        canvas = Image.alpha_composite(canvas, shadow)

    # Panel gradient fill
    fill = make_linear_gradient((w, h), grad_top, grad_bot, angle_deg=90.0)
    fill_mask = rounded_rect_mask((w, h), radius=radius, inset=shadow_pad, ss=2)
    fill = apply_alpha_mask(fill, fill_mask)
    canvas = Image.alpha_composite(canvas, fill)

    # Optional subtle glass specular sheen along top edge
    if glass_sheen:
        sheen = make_linear_gradient((w, h), (255, 255, 255, 42), (255, 255, 255, 0), angle_deg=90.0)
        sheen_mask = rounded_rect_mask((w, h), radius=radius, inset=shadow_pad + 1, ss=2)
        # Fade sheen out halfway down
        fade = Image.new("L", (w, h), 0)
        fpx = fade.load()
        half = max(1, (h - 2 * shadow_pad) // 2)
        for y in range(shadow_pad, min(h, shadow_pad + half)):
            v = int(round((1.0 - (y - shadow_pad) / float(half)) * 255))
            for x in range(w):
                fpx[x, y] = v
        sheen = apply_alpha_mask(sheen, ImageChops.multiply(sheen_mask, fade))
        canvas = Image.alpha_composite(canvas, sheen)

    # Crisp border
    if border_color[3] > 0:
        ring = rounded_ring_mask((w, h), radius=radius, stroke=border_width, inset=shadow_pad, ss=2)
        border_img = Image.new("RGBA", (w, h), border_color)
        border_img = apply_alpha_mask(border_img, ring)
        canvas = Image.alpha_composite(canvas, border_img)

    return canvas


def build_focus_frame(
    card_radius: int,
    focus_c1: RGBA,
    focus_c2: RGBA,
    glow_c1: RGBA,
    glow_c2: RGBA,
    stroke: float,
) -> Image.Image:
    """
    9-slice focus border + multi-tone outer halo (border="42" in Kodi XML).
    Canvas is 200x200 with 20px outer padding around the card edge so when
    placed behind a card at (-20, -20, +40, +40), the solid gradient ring
    (extending outward from pad=20 by `stroke` px) and outer glow sit cleanly
    around the outside of the poster artwork with zero occlusion.
    """
    w, h = 200, 200
    pad = 20
    st = max(3, int(round(stroke)))
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    # Outer soft halo extending outward around the crisp border
    halo_inset = max(4, pad - st - 3)
    halo_ring = rounded_ring_mask(
        (w, h), radius=card_radius + st + 3, stroke=stroke + 6.0, inset=halo_inset, ss=2
    )
    halo_grad = make_linear_gradient((w, h), glow_c1, glow_c2, angle_deg=35.0)
    halo = apply_alpha_mask(halo_grad, halo_ring)
    halo = halo.filter(ImageFilter.GaussianBlur(radius=6.5))
    # Clear the interior behind the poster so glow stays strictly outside
    inner_cut = rounded_rect_mask((w, h), radius=max(1, card_radius), inset=pad, ss=2)
    inv_inner = ImageChops.invert(inner_cut)
    halo = apply_alpha_mask(halo, inv_inner)
    canvas = Image.alpha_composite(canvas, halo)

    # Crisp multi-stop gradient border OUTSIDE the card edge (with 2px inward tuck to eliminate seams)
    border_inset = pad - st
    border_radius = card_radius + st
    border_ring = rounded_ring_mask(
        (w, h), radius=border_radius, stroke=stroke + 2.0, inset=border_inset, ss=2
    )
    border_grad = make_linear_gradient((w, h), focus_c1, focus_c2, angle_deg=35.0)
    border = apply_alpha_mask(border_grad, border_ring)
    canvas = Image.alpha_composite(canvas, border)

    # Subtle crisp outer specular rim for high TV contrast on any fanart backdrop
    rim_ring = rounded_ring_mask(
        (w, h), radius=border_radius, stroke=1.5, inset=border_inset, ss=2
    )
    rim = apply_alpha_mask(Image.new("RGBA", (w, h), (255, 255, 255, 115)), rim_ring)
    canvas = Image.alpha_composite(canvas, rim)
    return canvas


def build_pill_9slice(
    size: Tuple[int, int],
    radius: int,
    c1: RGBA,
    c2: RGBA,
    border_color: RGBA | None = None,
    glow_color: RGBA | None = None,
    left_accent_bar: RGBA | None = None,
    pad: int = 8,
) -> Image.Image:
    w, h = size
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    if glow_color and glow_color[3] > 0:
        gmask = rounded_rect_mask((w, h), radius=radius, inset=pad, ss=2)
        glow = Image.new("RGBA", (w, h), glow_color)
        glow = apply_alpha_mask(glow, gmask).filter(ImageFilter.GaussianBlur(radius=max(3, pad // 2)))
        canvas = Image.alpha_composite(canvas, glow)

    fill = make_linear_gradient((w, h), c1, c2, angle_deg=0.0)
    fmask = rounded_rect_mask((w, h), radius=radius, inset=pad, ss=2)
    fill = apply_alpha_mask(fill, fmask)
    canvas = Image.alpha_composite(canvas, fill)

    if left_accent_bar:
        bar = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        bdraw = ImageDraw.Draw(bar)
        bdraw.rounded_rectangle(
            [pad + 2, pad + 6, pad + 8, h - pad - 6], radius=3, fill=left_accent_bar
        )
        canvas = Image.alpha_composite(canvas, bar)

    if border_color and border_color[3] > 0:
        ring = rounded_ring_mask((w, h), radius=radius, stroke=1.5, inset=pad, ss=2)
        bimg = apply_alpha_mask(Image.new("RGBA", (w, h), border_color), ring)
        canvas = Image.alpha_composite(canvas, bimg)

    return canvas


def build_timeline_thumb(thumb_color: RGBA, glow_color: RGBA) -> Image.Image:
    size = 36
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    # Glow
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse([8, 8, size - 9, size - 9], fill=glow_color)
    glow = glow.filter(ImageFilter.GaussianBlur(radius=5.0))
    canvas = Image.alpha_composite(canvas, glow)
    # Core circle (supersampled)
    ss = 2
    core = Image.new("RGBA", (size * ss, size * ss), (0, 0, 0, 0))
    ImageDraw.Draw(core).ellipse(
        [10 * ss, 10 * ss, (size - 10) * ss - 1, (size - 10) * ss - 1], fill=thumb_color
    )
    core = core.resize((size, size), Image.Resampling.LANCZOS)
    return Image.alpha_composite(canvas, core)


def generate_skin(skin_id: str, spec: dict) -> None:
    sdir = OUT_ROOT / skin_id

    # 1. Focus frame + multi-tone outer halo (9-slice border="42")
    save_png(
        build_focus_frame(
            card_radius=spec["card_radius"],
            focus_c1=hex_rgba(spec["focus_grad"][0]),
            focus_c2=hex_rgba(spec["focus_grad"][1]),
            glow_c1=hex_rgba(spec["glow_grad"][0]),
            glow_c2=hex_rgba(spec["glow_grad"][1]),
            stroke=spec["focus_stroke"],
        ),
        sdir / "focus-frame.png",
    )

    # 2. Sidebar container panel (9-slice border="36")
    sb_rad = spec["panel_radius"] if spec["floating_sidebar"] else 0
    sb_pad = 12 if spec["floating_sidebar"] else 0
    save_png(
        build_panel_9slice(
            size=(180, 220),
            radius=sb_rad,
            grad_top=hex_rgba(spec["sidebar_grad"][0]),
            grad_bot=hex_rgba(spec["sidebar_grad"][1]),
            border_color=hex_rgba(spec["sidebar_border"]),
            glass_sheen=spec["osd_glass"],
            shadow_pad=sb_pad,
        ),
        sdir / "sidebar-panel.png",
    )

    # 3. Sidebar active (focused) & selected (unfocused) pills (9-slice border="24")
    is_gold_bar = spec["sidebar_style"] == "gold_left_bar"
    is_orb = spec["sidebar_style"] == "glass_orb"
    pill_rad = 10 if is_gold_bar else 18
    save_png(
        build_pill_9slice(
            size=(160, 72),
            radius=pill_rad,
            c1=hex_rgba(spec["sidebar_active_grad"][0]),
            c2=hex_rgba(spec["sidebar_active_grad"][1]),
            border_color=hex_rgba("60FFFFFF") if is_orb else None,
            glow_color=hex_rgba(spec["glow_grad"][0]),
            left_accent_bar=hex_rgba("FFE5A00D") if is_gold_bar else None,
            pad=6,
        ),
        sdir / "sidebar-active.png",
    )
    sel_rgba = hex_rgba(spec["sidebar_selected"])
    save_png(
        build_pill_9slice(
            size=(160, 72),
            radius=pill_rad,
            c1=sel_rgba,
            c2=sel_rgba,
            border_color=hex_rgba(spec["sidebar_border"]),
            left_accent_bar=hex_rgba("B0E5A00D") if is_gold_bar else None,
            pad=6,
        ),
        sdir / "sidebar-selected.png",
    )

    # 4. OSD bottom panel & top pill (9-slice border="36" / "28")
    osd_rad = spec["osd_radius"] if spec["floating_osd"] else 0
    osd_pad = 12 if spec["floating_osd"] else 0
    save_png(
        build_panel_9slice(
            size=(220, 160),
            radius=osd_rad,
            grad_top=hex_rgba(spec["osd_grad"][0]),
            grad_bot=hex_rgba(spec["osd_grad"][1]),
            border_color=hex_rgba(spec["osd_border"]),
            glass_sheen=spec["osd_glass"],
            shadow_pad=osd_pad,
        ),
        sdir / "osd-panel.png",
    )
    save_png(
        build_panel_9slice(
            size=(220, 100),
            radius=min(28, spec["osd_radius"]) if spec["floating_osd"] else 0,
            grad_top=hex_rgba(spec["osd_grad"][0]),
            grad_bot=hex_rgba(spec["osd_grad"][1]),
            border_color=hex_rgba(spec["osd_border"]),
            glass_sheen=spec["osd_glass"],
            shadow_pad=osd_pad,
        ),
        sdir / "osd-top-pill.png",
    )

    # 5. OSD transport buttons (9-slice border="24" / "32")
    btn_rad = 12 if spec["card_radius"] <= 8 else 22
    save_png(
        build_pill_9slice(
            size=(112, 96),
            radius=btn_rad,
            c1=hex_rgba(spec["osd_btn_focus"][0]),
            c2=hex_rgba(spec["osd_btn_focus"][1]),
            border_color=hex_rgba(spec["osd_border"]),
            glow_color=hex_rgba(spec["glow_grad"][0]),
            pad=8,
        ),
        sdir / "osd-btn-focus.png",
    )
    idle_btn = hex_rgba(spec["osd_btn_idle"])
    save_png(
        build_pill_9slice(
            size=(112, 96),
            radius=btn_rad,
            c1=idle_btn,
            c2=idle_btn,
            border_color=hex_rgba("22FFFFFF"),
            pad=8,
        ),
        sdir / "osd-btn-idle.png",
    )
    save_png(
        build_pill_9slice(
            size=(116, 116),
            radius=48 if spec["card_radius"] > 8 else 16,
            c1=hex_rgba(spec["osd_btn_focus"][0]),
            c2=hex_rgba(spec["osd_btn_focus"][1]),
            border_color=hex_rgba(spec["osd_border"]),
            glow_color=hex_rgba(spec["glow_grad"][0]),
            pad=10,
        ),
        sdir / "osd-play-focus.png",
    )

    # 6. Timeline track, gradient fill, and glowing thumb
    save_png(
        build_pill_9slice(
            size=(128, 16),
            radius=7,
            c1=hex_rgba(spec["timeline_track"]),
            c2=hex_rgba(spec["timeline_track"]),
            pad=0,
        ),
        sdir / "timeline-track.png",
    )
    tl_fill = make_linear_gradient(
        (512, 16), hex_rgba(spec["timeline_grad"][0]), hex_rgba(spec["timeline_grad"][1]), angle_deg=0.0
    )
    tl_mask = rounded_rect_mask((512, 16), radius=7, inset=0, ss=2)
    save_png(apply_alpha_mask(tl_fill, tl_mask), sdir / "timeline-fill.png")
    save_png(
        build_timeline_thumb(hex_rgba(spec["timeline_thumb"]), hex_rgba(spec["timeline_thumb_glow"])),
        sdir / "timeline-thumb.png",
    )

    # 7. Continue Watching gradient progress fill
    prog = make_linear_gradient(
        (256, 10), hex_rgba(spec["timeline_grad"][0]), hex_rgba(spec["timeline_grad"][1]), angle_deg=0.0
    )
    save_png(prog, sdir / "progress-fill.png")

    # 8. Now Playing Info Card (9-slice border="36")
    save_png(
        build_panel_9slice(
            size=(240, 200),
            radius=spec["panel_radius"],
            grad_top=hex_rgba(spec["osd_grad"][0]),
            grad_bot=hex_rgba(spec["osd_grad"][1]),
            border_color=hex_rgba(spec["osd_border"]),
            glass_sheen=spec["osd_glass"],
            shadow_pad=14,
            border_width=1.8,
        ),
        sdir / "info-card.png",
    )

    # 9. Action / Tab / Skip chips (distinct focused cursor vs selected vs idle, 9-slice border="22")
    chip_rad = 10 if spec["card_radius"] <= 8 else 22
    save_png(
        build_pill_9slice(
            size=(160, 64),
            radius=chip_rad,
            c1=hex_rgba(spec["chip_focus"][0]),
            c2=hex_rgba(spec["chip_focus"][1]),
            glow_color=hex_rgba(spec["glow_grad"][0]),
            pad=6,
        ),
        sdir / "chip-focus.png",
    )
    csel = hex_rgba(spec["chip_selected"])
    save_png(
        build_pill_9slice(
            size=(160, 64),
            radius=chip_rad,
            c1=csel,
            c2=csel,
            border_color=hex_rgba(spec["focus_grad"][0]),
            pad=6,
        ),
        sdir / "chip-selected.png",
    )
    cidle = hex_rgba(spec["chip_idle"])
    save_png(
        build_pill_9slice(
            size=(160, 64),
            radius=chip_rad,
            c1=cidle,
            c2=cidle,
            border_color=hex_rgba(spec["sidebar_border"]),
            pad=6,
        ),
        sdir / "chip-idle.png",
    )

    # 10. Dialog / Dropdown panel (9-slice border="32")
    save_png(
        build_panel_9slice(
            size=(200, 200),
            radius=min(24, spec["panel_radius"]),
            grad_top=hex_rgba(spec["dialog_grad"][0]),
            grad_bot=hex_rgba(spec["dialog_grad"][1]),
            border_color=hex_rgba(spec["dialog_border"]),
            glass_sheen=spec["osd_glass"],
            shadow_pad=12,
        ),
        sdir / "dialog-panel.png",
    )


def main() -> None:
    print(f"Generating modern skin assets into {OUT_ROOT} ...")
    generate_masks()
    generate_scrims()
    for skin_id, spec in SKIN_SPECS.items():
        generate_skin(skin_id, spec)
        print(f"  [ok] {skin_id}")
    total = sum(1 for _ in OUT_ROOT.rglob("*.png"))
    print(f"Done: {total} PNG assets generated.")


if __name__ == "__main__":
    main()
