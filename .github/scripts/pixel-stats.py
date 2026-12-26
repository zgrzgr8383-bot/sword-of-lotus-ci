#!/usr/bin/env python3
"""Pixel stats for judge screenshots: size, unique colors (sampled), mean RGB, black ratio."""
import sys
from PIL import Image

for path in sys.argv[1:]:
    try:
        im = Image.open(path).convert("RGB")
    except Exception as e:
        print(f"{path}: ERROR {e}")
        continue
    w, h = im.size
    small = im.resize((min(w, 320), max(1, int(h * min(w, 320) / w))))
    px = list(small.getdata())
    uniq = len(set(px))
    n = len(px)
    mean = tuple(sum(c[i] for c in px) / n for i in range(3))
    black = sum(1 for c in px if sum(c) < 30) / n
    pink = sum(1 for c in px if c[0] > 200 and c[1] < 80 and c[2] > 200) / n
    print(f"{path}: {w}x{h} uniq_sampled={uniq} mean=({mean[0]:.1f},{mean[1]:.1f},{mean[2]:.1f}) "
          f"black_ratio={black:.3f} pink_ratio={pink:.4f}")
