"""build/web_shots/<lang>/NN-name.png -> web/assets/screens/<lang>/N-name-v3.webp (540 x 1080).

Bump VERSION when the screenshots change: /assets is cached for a year.
"""
from pathlib import Path

from PIL import Image

VERSION = 'v3'
root = Path(__file__).resolve().parents[2]
for png in sorted((root / 'build/web_shots').glob('*/*.png')):
    lang, (num, name) = png.parent.name, png.stem.split('-', 1)
    out = root / f'web/assets/screens/{lang}/{int(num)}-{name}-{VERSION}.webp'
    out.parent.mkdir(parents=True, exist_ok=True)
    Image.open(png).convert('RGB').resize((540, 1080), Image.LANCZOS).save(out, 'WEBP', quality=82, method=6)
    print(out.relative_to(root), out.stat().st_size // 1024, 'KB')
