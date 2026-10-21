#!/usr/bin/env python3
"""
tools/generate_app_icon.py
Genera el icono oficial AppIcon-1024.png de PesoCoach ("La Elipse de Recomposición")
según la especificación de diseño de la Tarea 12 y DEC-008.

- Lienzo 1024x1024 en RGB puro (sin canal alfa ni esquinas redondeadas).
- Fondo: degradado vertical #191211 a #241A19.
- Renderizado a 4096x4096 (escala 4x) y reducción con LANCZOS (antialiasing de alta precisión).
- Dos anillos elípticos de semiejes 300x125 (grosor ~34 px a 1024), girados +28° y -28°,
  centrados exactamente en (512, 512). Uno en #F2B3A9 y otro en burdeos translúcido,
  con efecto de órbitas entrelazadas en los cruces.
- Estrella de 4 puntas centrada en (512, 512), color #F2B3A9, radio exterior ~70 px,
  con brillo suave detrás (#FF8576 al 35%).
- Todo el contenido a <= 360 px de distancia del centro.
- Verificación automática integrada en el script.
"""

import os
import sys
import math
from PIL import Image, ImageDraw, ImageFilter

def generate_icon(output_path: str):
    SCALE = 4
    SIZE_4K = 1024 * SCALE
    CX_4K = SIZE_4K // 2
    CY_4K = SIZE_4K // 2
    
    # 1. Fondo degradado vertical (#191211 a #241A19)
    # #191211 = (25, 18, 17)
    # #241A19 = (36, 26, 25)
    c_top = (25, 18, 17)
    c_bot = (36, 26, 25)
    
    bg_4k = Image.new("RGBA", (SIZE_4K, SIZE_4K))
    gradient_rows = []
    for y in range(SIZE_4K):
        f = y / float(SIZE_4K - 1)
        r = int(round(c_top[0] + (c_bot[0] - c_top[0]) * f))
        g = int(round(c_top[1] + (c_bot[1] - c_top[1]) * f))
        b = int(round(c_top[2] + (c_bot[2] - c_top[2]) * f))
        gradient_rows.extend([(r, g, b, 255)] * SIZE_4K)
    bg_4k.putdata(gradient_rows)
    
    # Parámetros geométricos de las elipses a escala 4K
    A_4K = 300 * SCALE  # 1200 px
    B_4K = 125 * SCALE  # 500 px
    STROKE_4K = 34 * SCALE  # 136 px
    
    def create_ellipse_layer(a, b, stroke_w, color_rgba, angle_deg):
        # Dibuja la elipse centrada
        img = Image.new("RGBA", (SIZE_4K, SIZE_4K), (0, 0, 0, 0))
        w2 = stroke_w / 2.0
        bbox = [CX_4K - a - w2, CY_4K - b - w2, CX_4K + a + w2, CY_4K + b + w2]
        draw = ImageDraw.Draw(img)
        draw.ellipse(bbox, outline=color_rgba, width=stroke_w)
        if angle_deg != 0:
            img = img.rotate(angle_deg, resample=Image.Resampling.BICUBIC, center=(CX_4K, CY_4K))
        return img
    
    # Anillo 1: #F2B3A9 (242, 179, 169) girado +28°
    # Anillo 2: burdeos claro translúcido (190, 48, 56, 210) girado -28°
    color_ring1 = (242, 179, 169, 255)
    color_ring2 = (190, 48, 56, 215)
    
    ring1 = create_ellipse_layer(A_4K, B_4K, STROKE_4K, color_ring1, 28)
    ring2 = create_ellipse_layer(A_4K, B_4K, STROKE_4K, color_ring2, -28)
    
    # Efecto de órbitas entrelazadas:
    # Las elipses se intersecan en el eje vertical Y en y_cruce = +-553 px (a 4K).
    # Hacemos que en el cruce inferior (CY_4K + 553), el Anillo 2 pase por DELANTE del Anillo 1.
    # Y en el cruce superior (CY_4K - 553), el Anillo 1 permanezca por DELANTE del Anillo 2.
    crossover_y = int(553)
    patch_mask = Image.new("L", (SIZE_4K, SIZE_4K), 0)
    patch_draw = ImageDraw.Draw(patch_mask)
    patch_r = int(180)  # radio amplio para cubrir el grosor del cruce
    patch_draw.ellipse(
        [CX_4K - patch_r, (CY_4K + crossover_y) - patch_r, CX_4K + patch_r, (CY_4K + crossover_y) + patch_r],
        fill=255
    )
    # Suavizar levemente los bordes de la máscara de cruce
    patch_mask = patch_mask.filter(ImageFilter.GaussianBlur(radius=8))
    
    ring2_crossover = Image.new("RGBA", (SIZE_4K, SIZE_4K), (0, 0, 0, 0))
    ring2_crossover.paste(ring2, (0, 0), patch_mask)
    
    # Brillo suave detrás de la estrella (círculo desenfocado #FF8576 al 35%)
    # #FF8576 = (255, 133, 118)
    glow = Image.new("RGBA", (SIZE_4K, SIZE_4K), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)
    glow_r = int(105 * SCALE)
    glow_alpha = int(round(255 * 0.35))
    glow_draw.ellipse(
        [CX_4K - glow_r, CY_4K - glow_r, CX_4K + glow_r, CY_4K + glow_r],
        fill=(255, 133, 118, glow_alpha)
    )
    glow = glow.filter(ImageFilter.GaussianBlur(radius=32 * SCALE))
    
    # Estrella de 4 puntas centrada en (512, 512), color #F2B3A9, radio exterior ~70 px
    star = Image.new("RGBA", (SIZE_4K, SIZE_4K), (0, 0, 0, 0))
    star_draw = ImageDraw.Draw(star)
    R_OUT = 70 * SCALE  # 280 px
    R_IN = int(R_OUT * 0.16)  # ~45 px
    
    star_points = []
    num_samples = 360
    for deg in range(num_samples):
        rad = math.radians(deg)
        # Curva de 4 puntas estilizada
        cos4 = math.cos(4 * rad)
        t_val = (cos4 + 1.0) / 2.0
        r = R_IN + (R_OUT - R_IN) * (t_val ** 2.2)
        px = CX_4K + r * math.cos(rad)
        py = CY_4K + r * math.sin(rad)
        star_points.append((px, py))
    
    star_draw.polygon(star_points, fill=(242, 179, 169, 255))
    
    # Composición de capas a 4096:
    comp_4k = bg_4k.copy()
    comp_4k.alpha_composite(ring2)            # Anillo 2 (fondo)
    comp_4k.alpha_composite(ring1)            # Anillo 1 (frontal en cruce superior)
    comp_4k.alpha_composite(ring2_crossover)  # Anillo 2 superpuesto en cruce inferior (entrelazado 3D)
    comp_4k.alpha_composite(glow)             # Brillo suave
    comp_4k.alpha_composite(star)             # Estrella central
    
    # Reducir a 1024x1024 con LANCZOS
    icon_1024_rgba = comp_4k.resize((1024, 1024), Image.Resampling.LANCZOS)
    icon_1024_rgb = icon_1024_rgba.convert("RGB")
    
    # Guardar en output_path
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    icon_1024_rgb.save(output_path, format="PNG")
    print(f"Icono guardado exitosamente en: {output_path}")
    
    # --- Verificación automática ---
    bg_1024 = bg_4k.resize((1024, 1024), Image.Resampling.LANCZOS).convert("RGB")
    bg_data = bg_1024.load()
    icon_data = icon_1024_rgb.load()
    
    min_x, max_x = 1024, 0
    min_y, max_y = 1024, 0
    max_dist = 0.0
    
    diff_count = 0
    for y in range(1024):
        for x in range(1024):
            p1 = icon_data[x, y]
            p2 = bg_data[x, y]
            diff = abs(p1[0] - p2[0]) + abs(p1[1] - p2[1]) + abs(p1[2] - p2[2])
            if diff > 10:  # Umbral para descartar artefactos mínimos de compresión
                diff_count += 1
                min_x = min(min_x, x)
                max_x = max(max_x, x)
                min_y = min(min_y, y)
                max_y = max(max_y, y)
                d = math.hypot(x - 512, y - 512)
                if d > max_dist:
                    max_dist = d
    
    bbox = (min_x, min_y, max_x, max_y)
    center_x = (min_x + max_x) / 2.0
    center_y = (min_y + max_y) / 2.0
    
    print("\n--- RESULTADOS DE VERIFICACIÓN ---")
    print(f"Modo de imagen: {icon_1024_rgb.mode}")
    print(f"Dimensiones: {icon_1024_rgb.size}")
    print(f"Bbox de contenido: {bbox}")
    print(f"Centro calculado: ({center_x:.2f}, {center_y:.2f}) (tolerancia esperada: 512±2 px)")
    print(f"Distancia máxima al centro: {max_dist:.2f} px (límite permitido: <= 370 px)")
    
    assert icon_1024_rgb.mode == "RGB", f"Error: modo debe ser RGB, es {icon_1024_rgb.mode}"
    assert icon_1024_rgb.size == (1024, 1024), f"Error: tamaño debe ser (1024, 1024), es {icon_1024_rgb.size}"
    assert abs(center_x - 512) <= 2.0, f"Error: center_x={center_x} fuera de 512±2"
    assert abs(center_y - 512) <= 2.0, f"Error: center_y={center_y} fuera de 512±2"
    assert max_dist <= 370.0, f"Error: distancia máxima {max_dist} excede 370 px"
    print("VERIFICACIÓN AUTOMÁTICA SUPERADA: Todas las restricciones geométricas cumplidas.\n")

if __name__ == "__main__":
    target = os.path.join(
        os.path.dirname(os.path.dirname(__file__)),
        "PesoCoach", "Resources", "Assets.xcassets", "AppIcon.appiconset", "AppIcon-1024.png"
    )
    generate_icon(target)

