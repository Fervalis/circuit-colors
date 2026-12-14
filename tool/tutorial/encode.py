# Converts the screens rendered by shots_test.dart to the WebP files the app
# ships, and removes the ones no step uses any more.
# usage: python3 tool/tutorial/encode.py   (needs Pillow)
import glob, os
from PIL import Image

SRC, DST = 'build/tutorial_shots', 'assets/tutorial'
for lang in ('en', 'es'):
    os.makedirs(f'{DST}/{lang}', exist_ok=True)
    keep = set()
    for png in sorted(glob.glob(f'{SRC}/{lang}/*.png')):
        name = os.path.splitext(os.path.basename(png))[0]
        keep.add(name)
        Image.open(png).convert('RGB').save(f'{DST}/{lang}/{name}.webp', 'WEBP', quality=80, method=6)
    for old in glob.glob(f'{DST}/{lang}/*.webp'):
        if os.path.splitext(os.path.basename(old))[0] not in keep:
            os.remove(old)
