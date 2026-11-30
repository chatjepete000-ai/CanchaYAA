"""Genera el ícono y la imagen de arranque de CanchaYA (solo código).

Dibujo: fondo verde CanchaYA, una cancha de fútbol en blanco (borde,
línea central, círculo central y áreas) y el punto central dorado.

Uso (desde la raíz del proyecto, requiere Pillow):

    python3 tool/generate_app_icon.py

Escribe:
- android/app/src/main/res/mipmap-*/ic_launcher.png      (ícono clásico)
- android/app/src/main/res/mipmap-*/ic_launcher_foreground.png (adaptativo)
- android/app/src/main/res/drawable-*/splash_logo.png   (pantalla de carga)
- assets/branding/app_icon_1024.png                      (tienda, 512 en Play)
- web/icons/*.png y web/favicon.png
"""

from pathlib import Path

from PIL import Image, ImageDraw

GREEN = (14, 122, 62, 255)        # #0E7A3E
GREEN_DARK = (11, 61, 37, 255)    # #0B3D25
WHITE = (255, 255, 255, 255)
GOLD = (242, 183, 5, 255)         # #F2B705

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"

DENSITIES = {
    "mdpi": 1.0,
    "hdpi": 1.5,
    "xhdpi": 2.0,
    "xxhdpi": 3.0,
    "xxxhdpi": 4.0,
}

SCALE = 4  # se dibuja grande y se reduce para bordes suaves


def draw_pitch(draw: ImageDraw.ImageDraw, box, line: float) -> None:
    """Cancha vertical dentro de box=(x0, y0, x1, y1)."""
    x0, y0, x1, y1 = box
    w = x1 - x0
    h = y1 - y0
    lw = max(1, round(line))
    radius = w * 0.08

    draw.rounded_rectangle(box, radius=radius, outline=WHITE, width=lw)

    cy = y0 + h / 2
    draw.line((x0, cy, x1, cy), fill=WHITE, width=lw)

    r = w * 0.2
    cx = x0 + w / 2
    draw.ellipse((cx - r, cy - r, cx + r, cy + r), outline=WHITE, width=lw)

    # Áreas grandes arriba y abajo.
    aw = w * 0.5
    ah = h * 0.14
    draw.rectangle((cx - aw / 2, y0, cx + aw / 2, y0 + ah), outline=WHITE, width=lw)
    draw.rectangle((cx - aw / 2, y1 - ah, cx + aw / 2, y1), outline=WHITE, width=lw)

    # Punto central dorado.
    dot = w * 0.085
    draw.ellipse((cx - dot, cy - dot, cx + dot, cy + dot), fill=GOLD)


def legacy_icon(size: int) -> Image.Image:
    """Ícono cuadrado redondeado (Android < 8 y web)."""
    big = size * SCALE
    img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle((0, 0, big - 1, big - 1), radius=big * 0.22, fill=GREEN)
    margin_x = big * 0.27
    margin_y = big * 0.17
    draw_pitch(draw, (margin_x, margin_y, big - margin_x, big - margin_y), big * 0.035)
    return img.resize((size, size), Image.LANCZOS)


def foreground(size: int) -> Image.Image:
    """Capa frontal del ícono adaptativo (108 dp, zona segura 66 dp)."""
    big = size * SCALE
    img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    # Zona segura: 66/108 del lado, centrada.
    safe = big * 66 / 108
    left = (big - safe) / 2
    pitch_w = safe * 0.62
    pitch_h = safe * 0.92
    x0 = (big - pitch_w) / 2
    y0 = left + (safe - pitch_h) / 2
    draw_pitch(draw, (x0, y0, x0 + pitch_w, y0 + pitch_h), big * 0.022)
    return img.resize((size, size), Image.LANCZOS)


def store_icon(size: int = 1024) -> Image.Image:
    """Ícono cuadrado sin transparencia (Google Play recorta las esquinas)."""
    big = size * 2
    img = Image.new("RGBA", (big, big), GREEN)
    draw = ImageDraw.Draw(img)
    margin_x = big * 0.27
    margin_y = big * 0.17
    draw_pitch(draw, (margin_x, margin_y, big - margin_x, big - margin_y), big * 0.035)
    return img.resize((size, size), Image.LANCZOS).convert("RGB")


def main() -> None:
    for name, factor in DENSITIES.items():
        folder = RES / f"mipmap-{name}"
        folder.mkdir(parents=True, exist_ok=True)
        legacy_icon(round(48 * factor)).save(folder / "ic_launcher.png")
        foreground(round(108 * factor)).save(folder / "ic_launcher_foreground.png")

        drawable = RES / f"drawable-{name}"
        drawable.mkdir(parents=True, exist_ok=True)
        legacy_icon(round(120 * factor)).save(drawable / "splash_logo.png")

    branding = ROOT / "assets/branding"
    branding.mkdir(parents=True, exist_ok=True)
    store_icon(1024).save(branding / "app_icon_1024.png")
    store_icon(512).save(branding / "app_icon_512_play.png")

    web = ROOT / "web"
    if web.exists():
        (web / "icons").mkdir(exist_ok=True)
        legacy_icon(32).save(web / "favicon.png")
        for size in (192, 512):
            legacy_icon(size).save(web / "icons" / f"Icon-{size}.png")
            foreground(size).save(web / "icons" / f"Icon-maskable-{size}.png")

    print("Ícono y pantalla de carga generados.")


if __name__ == "__main__":
    main()
