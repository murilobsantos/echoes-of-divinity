#!/usr/bin/env python3
"""Copy PixelLab animation frames into the repo, renaming to the numeric
sequence the frame-animation system expects (0.png, 1.png, ...).

Source: ~/workspace/echoes-cenario-novo/sentinela (generated frames, not in
the repo). Destination: assets/ inside this repo. Idempotent: re-running
overwrites the same files. Verifies frame count, size and transparency.

Usage: python3 tools/build_pixellab_animations.py [--source DIR]
"""
import argparse
import os
import shutil
import sys

from PIL import Image

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# (source subdir, destination subdir, expected (width, height), frames)
CLIPS = [
    ("ataque-pixellab-v2", "assets/sprites/marble_sentinel/animations/attack_overhead", (80, 256), 9),
    ("ataque-pixellab-slam", "assets/sprites/marble_sentinel/animations/attack_slam", (80, 256), 9),
    ("ataque-pixellab-roar", "assets/sprites/marble_sentinel/animations/roar", (80, 256), 9),
    ("ataque-pixellab-sweep", "assets/sprites/marble_sentinel/animations/attack_sweep", (80, 256), 9),
    ("ataque-pixellab-morte", "assets/sprites/marble_sentinel/animations/death", (80, 256), 9),
    ("ataque-pixellab-parry", "assets/sprites/vessel_rework/stage_1/parry", (128, 128), 9),
]

# The guard clip is frame 0 of every Sentinel clip (the standing pose).
GUARD_SOURCE = ("ataque-pixellab-v2", "frame-00.png")


def copy_clip(source_dir, dest_dir, expected_size, frame_count):
    os.makedirs(dest_dir, exist_ok=True)
    for index in range(frame_count):
        src = os.path.join(source_dir, "frame-%02d.png" % index)
        if not os.path.isfile(src):
            raise SystemExit("missing frame: %s" % src)
        image = Image.open(src)
        if image.size != expected_size:
            raise SystemExit("%s: expected %s, got %s" % (src, expected_size, image.size))
        if image.mode != "RGBA":
            raise SystemExit("%s: expected RGBA, got %s" % (src, image.mode))
        alpha = image.getchannel("A")
        if alpha.getextrema() == (255, 255):
            raise SystemExit("%s: fully opaque, transparency lost" % src)
        dest = os.path.join(dest_dir, "%d.png" % index)
        shutil.copyfile(src, dest)
    return frame_count


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", default=os.path.expanduser("~/workspace/echoes-cenario-novo/sentinela"))
    args = parser.parse_args()
    total = 0
    for subdir, dest_rel, size, count in CLIPS:
        copied = copy_clip(os.path.join(args.source, subdir), os.path.join(REPO, dest_rel), size, count)
        total += copied
        print("%s -> %s (%d frames)" % (subdir, dest_rel, copied))
    guard_src = os.path.join(args.source, GUARD_SOURCE[0], GUARD_SOURCE[1])
    guard_dest_dir = os.path.join(REPO, "assets/sprites/marble_sentinel/animations/guard")
    os.makedirs(guard_dest_dir, exist_ok=True)
    shutil.copyfile(guard_src, os.path.join(guard_dest_dir, "0.png"))
    total += 1
    print("%s/%s -> assets/sprites/marble_sentinel/animations/guard/0.png" % GUARD_SOURCE)
    print("total frames copied: %d" % total)


if __name__ == "__main__":
    main()
