"""Put book files on the Manna board over USB (no WiFi needed).

Usage (in the Manna folder):
    python bible-tools/upload_books_usb.py bible-output --folder Bible --port COM3

It builds a LittleFS image of the book storage (/books/<folder>/*.txt) and writes it
to the board. WARNING: this REPLACES everything in the book storage (all books,
page caches, list, custom sleep image). Settings, reading positions and bookmarks
(kept in NVS) are not touched.
The text is cleaned the same way as the web upload (normalizeTypography + compactText).
"""
import argparse
import glob
import os
import re
import shutil
import subprocess
import sys
import tempfile

# Must match partitions.csv: spiffs, 0x290000, 0x570000
FS_OFFSET = 0x290000
FS_SIZE = 0x570000

TOOLS = os.path.expandvars(r"%LOCALAPPDATA%\Arduino15\packages\esp32\tools")

REPLACE = {
    " ": " ", "«": '"', "»": '"',
    "‘": "'", "’": "'", "‚": "'", "‛": "'",
    "“": '"', "”": '"', "„": '"', "‟": '"', "‹": '"', "›": '"',
    "–": "-", "—": "-", "―": "-", "…": "...",
}


def clean_text(t):
    t = t.lstrip("﻿")
    for a, b in REPLACE.items():
        t = t.replace(a, b)
    t = t.replace("\r", "").replace("\t", " ")
    t = re.sub(r" {2,}", " ", t)
    t = re.sub(r" +\n", "\n", t)
    t = re.sub(r"\n{3,}", "\n\n", t)
    return t.rstrip(" \n")


def find_tool(name):
    hits = sorted(glob.glob(os.path.join(TOOLS, "**", name), recursive=True))
    if not hits:
        sys.exit(f"Cannot find {name} in {TOOLS}. Is the esp32 board package installed?")
    return hits[-1]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("books", help="folder with the .txt book files")
    ap.add_argument("--folder", default="Bible", help="folder name on the device (default: Bible)")
    ap.add_argument("--port", default="COM3")
    ap.add_argument("--image-only", action="store_true", help="build the image but do not write it")
    args = ap.parse_args()

    files = sorted(f for f in os.listdir(args.books) if f.lower().endswith(".txt"))
    if not files:
        sys.exit("No .txt files found.")

    work = tempfile.mkdtemp(prefix="manna_fs_")
    try:
        target = os.path.join(work, "data", "books", args.folder)
        os.makedirs(target)
        total = 0
        for f in files:
            text = clean_text(open(os.path.join(args.books, f), encoding="utf-8").read())
            data = text.encode("utf-8")
            open(os.path.join(target, f), "wb").write(data)
            total += len(data)
            print(f"  {f}: {len(data) / 1024:.0f} KB")
        print(f"{len(files)} books, {total / 1024 / 1024:.2f} MB of {FS_SIZE / 1024 / 1024:.2f} MB")

        image = os.path.join(work, "books.bin")
        subprocess.run([find_tool("mklittlefs.exe"), "-c", os.path.join(work, "data"),
                        "-b", "4096", "-p", "256", "-s", str(FS_SIZE), image], check=True)
        if args.image_only:
            out = os.path.join(args.books, "books_littlefs.bin")
            shutil.copy(image, out)
            print("Image saved:", out)
            return
        subprocess.run([find_tool("esptool.exe"), "--chip", "esp32s3", "--port", args.port,
                        "--baud", "921600", "write-flash", hex(FS_OFFSET), image], check=True)
        print("Done. The board restarts and shows the books.")
    finally:
        shutil.rmtree(work, ignore_errors=True)


if __name__ == "__main__":
    main()
