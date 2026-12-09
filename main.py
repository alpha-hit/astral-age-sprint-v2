"""Astral Age Sprint: One Minute of Star Magic — entry program.

The video (video.mp4) was made beforehand by build_video.sh from four
original stills: a 55.8-second vertical pilot for an 80s New Age space
magic fantasy series, following a hooded traveller from a chrome ridge
under a nebula sky, through a chrome pyramid's sigil portal, to a ringed
planet where the traveller returns holding a star-seed.

This program is what make.fun runs: it hands in the sheet of 8 stills
(keyframes.jpg, made from video.mp4 with the exact ffmpeg commands in
the bounty rules) by copying it to /output/entry.png and printing that
path. Standard library only; deterministic.
"""

import os
import shutil

HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    out_dir = os.environ.get("MAKEFUN_OUTPUT_DIR", "/output")
    src = os.path.join(HERE, "keyframes.jpg")
    if not os.path.isfile(src):
        raise SystemExit("keyframes.jpg missing next to main.py")
    out_path = os.path.join(out_dir, "entry.png")
    os.makedirs(out_dir, exist_ok=True)
    shutil.copyfile(src, out_path)
    print(out_path)


if __name__ == "__main__":
    main()
