"""Iconos de todas las plataformas a partir de assets/icono/original.webp. Uso: python3 Migration_Tools/iconos.py"""
from pathlib import Path
from PIL import Image
R = Path(__file__).resolve().parents[1] / 'Godot_Project/assets/icono'
o = Image.open(R / 'original.webp').convert('RGB')
FONDO = (11, 6, 8)
o.resize((1024, 1024), Image.LANCZOS).save(R / 'ios-1024.png')
o.resize((192, 192), Image.LANCZOS).save(R / 'android-192.png')
# Icono adaptable: el sistema recorta hasta el 66 % central, así que el sombrero se queda dentro
f = Image.new('RGBA', (432, 432), FONDO + (255,)); q = o.resize((372, 372), Image.LANCZOS); f.paste(q, (30, 30)); f.save(R / 'android-frente.png')
Image.new('RGB', (432, 432), FONDO).save(R / 'android-fondo.png')
g = o.convert('L').resize((372, 372), Image.LANCZOS).point(lambda v: 255 if v > 95 else 0); m = Image.new('RGBA', (432, 432), (255, 255, 255, 0)); a = Image.new('L', (432, 432), 0); a.paste(g, (30, 30)); m.putalpha(a); m.save(R / 'android-mono.png')
s = Image.new('RGB', (480, 480), FONDO); s.paste(o.resize((288, 288), Image.LANCZOS), (96, 96)); s.save(R / 'arranque.png')
o.resize((256, 256), Image.LANCZOS).save(R / 'windows.ico', sizes=[(n, n) for n in (16, 24, 32, 48, 64, 128, 256)])
