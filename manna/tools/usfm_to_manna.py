"""Convert USFM or USX Bible books into Manna book files (one verse per line).

Usage:
    python usfm_to_manna.py <input .SFM / .usfm / .usx files or folder> -o <output folder>

Each output line looks like:  Genesis 1:1  <verse text>
Output files are named 01_Genesis.txt ... 66_Revelation.txt (UTF-8, no blank lines).
The verse text is kept in its normal (logical) Unicode order, also for right-to-left
languages such as Kurdish Sorani. Footnotes, cross references, headings and intro
text are removed.
"""
import argparse
import os
import re
import sys

# USFM book ID -> (number, English name), Protestant order.
BOOKS = [
    "GEN Genesis", "EXO Exodus", "LEV Leviticus", "NUM Numbers", "DEU Deuteronomy",
    "JOS Joshua", "JDG Judges", "RUT Ruth", "1SA 1 Samuel", "2SA 2 Samuel",
    "1KI 1 Kings", "2KI 2 Kings", "1CH 1 Chronicles", "2CH 2 Chronicles", "EZR Ezra",
    "NEH Nehemiah", "EST Esther", "JOB Job", "PSA Psalms", "PRO Proverbs",
    "ECC Ecclesiastes", "SNG Song of Solomon", "ISA Isaiah", "JER Jeremiah",
    "LAM Lamentations", "EZK Ezekiel", "DAN Daniel", "HOS Hosea", "JOL Joel",
    "AMO Amos", "OBA Obadiah", "JON Jonah", "MIC Micah", "NAM Nahum", "HAB Habakkuk",
    "ZEP Zephaniah", "HAG Haggai", "ZEC Zechariah", "MAL Malachi", "MAT Matthew",
    "MRK Mark", "LUK Luke", "JHN John", "ACT Acts", "ROM Romans", "1CO 1 Corinthians",
    "2CO 2 Corinthians", "GAL Galatians", "EPH Ephesians", "PHP Philippians",
    "COL Colossians", "1TH 1 Thessalonians", "2TH 2 Thessalonians", "1TI 1 Timothy",
    "2TI 2 Timothy", "TIT Titus", "PHM Philemon", "HEB Hebrews", "JAS James",
    "1PE 1 Peter", "2PE 2 Peter", "1JN 1 John", "2JN 2 John", "3JN 3 John",
    "JUD Jude", "REV Revelation",
]
BOOK_INFO = {b.split(" ", 1)[0]: (i + 1, b.split(" ", 1)[1]) for i, b in enumerate(BOOKS)}

# Paragraph markers whose text is NOT Bible text (headings, titles, intro, ...).
SKIP_PARA = re.compile(
    r"^(id|ide|rem|h|toc\d*|toca\d*|mt\d*|mte\d*|imt\d*|imte\d*|is\d*|ip|ipi|im|imi|ipq|imq|ipr|"
    r"iq\d*|ib|ili\d*|iot|io\d*|iex|ie|s\d*|ms\d*|mr|sr|r|sp|sd\d*|cl|cd|cp|ca|lit|restore|sts|usfm|"
    r"periph|d)$"
)
# Paragraph markers that hold verse text (poetry, paragraphs, lists ...).
TEXT_PARA = re.compile(
    r"^(p|m|po|pr|pc|pm|pmo|pmc|pmr|pi\d*|mi|nb|cls|li\d*|lh|lf|lim\d*|q\d*|qr|qc|qa|qm\d*|"
    r"b|tr|th\d*|thr\d*|tc\d*|tcr\d*|pb)$"
)

NOTE_RE = re.compile(r"\\(f|fe|ef|x|ex)\s.*?\\\1\*", re.S)
FIG_RE = re.compile(r"\\fig\s.*?\\fig\*", re.S)
WORD_ATTR_RE = re.compile(r"\|[^\\]*?(?=\\\+?[a-z]+\d*\*)")   # "|lemma=..." before a closing marker
MARKER_RE = re.compile(r"\\(\+?[a-z]+\d*\*?)")


def convert_book(path):
    text = open(path, encoding="utf-8-sig").read()
    m = re.search(r"\\id\s+(\w{3})", text)
    if not m or m.group(1).upper() not in BOOK_INFO:
        raise ValueError(f"{path}: unknown or missing \\id")
    book_id = m.group(1).upper()
    number, name = BOOK_INFO[book_id]

    text = NOTE_RE.sub("", text)
    text = FIG_RE.sub("", text)
    text = WORD_ATTR_RE.sub("", text)

    verses = []          # (chapter, verse label, text)
    unknown = set()
    chapter, verse, buf = 0, None, []
    skipping = True

    def flush():
        if chapter and verse is not None:
            t = re.sub(r"\s+", " ", "".join(buf)).strip()
            if t:
                verses.append((chapter, verse, t))

    parts = MARKER_RE.split(text)
    # parts = [text, marker, text, marker, text, ...]
    for i in range(1, len(parts), 2):
        marker, content = parts[i], parts[i + 1]
        base = marker.lstrip("+").rstrip("*")
        is_close = marker.endswith("*")
        if not is_close and content[:1] in (" ", "\t", "\r", "\n"):
            content = content[1:]  # one space after an opening marker belongs to the marker

        if base == "c" and not is_close:
            flush()
            mm = re.match(r"\s*(\d+)", content)
            chapter = int(mm.group(1)) if mm else chapter
            verse, buf, skipping = None, [], True
            continue
        if base == "v" and not is_close:
            flush()
            mm = re.match(r"\s*(\S+)\s?", content)
            verse = mm.group(1) if mm else "?"
            buf = [content[mm.end():] if mm else content]
            skipping = False
            continue
        if not is_close and SKIP_PARA.match(base):
            skipping = True
            continue
        if not is_close and TEXT_PARA.match(base):
            skipping = False
            if verse is not None:
                buf.append(" " + content)
            continue
        # Character markers (\em, \add, \nd, \wj, \w ...): keep the words inside.
        if base not in ("em", "add", "nd", "wj", "w", "qs", "xt", "bk", "it", "bd", "bdit", "sc",
                        "k", "tl", "pn", "png", "addpn", "dc", "sls", "rq", "ord", "no", "sup", "qt", "rb"):
            unknown.add(marker)
        if not skipping and verse is not None:
            buf.append(content)
    flush()

    lines = [f"{name} {c}:{v}  {t}" for c, v, t in verses]
    return number, name, book_id, lines, unknown


def convert_usx(path):
    """Same as convert_book, for USX (XML) files."""
    import xml.etree.ElementTree as ET
    root = ET.parse(path).getroot()
    book = root.find("book")
    book_id = (book.get("code") if book is not None else "").upper()
    if book_id not in BOOK_INFO:
        raise ValueError(f"{path}: unknown or missing <book code>")
    number, name = BOOK_INFO[book_id]

    verses = []
    unknown = set()
    state = {"chapter": 0, "verse": None, "buf": []}

    def flush():
        if state["chapter"] and state["verse"] is not None:
            t = re.sub(r"\s+", " ", "".join(state["buf"])).strip()
            if t:
                verses.append((state["chapter"], state["verse"], t))
        state["verse"], state["buf"] = None, []

    def add(text):
        if text and state["verse"] is not None:
            state["buf"].append(text)

    def walk(el, skip):
        tag, style = el.tag, el.get("style") or ""
        if tag == "chapter":
            if el.get("number"):
                flush()
                state["chapter"] = int(re.match(r"\d+", el.get("number")).group())
            return
        if tag == "verse":
            flush()
            if el.get("number") and not el.get("eid"):
                state["verse"] = el.get("number")
            return
        if tag in ("note", "figure", "sidebar", "book"):
            return
        if tag == "para":
            if SKIP_PARA.match(style):
                return
            if not TEXT_PARA.match(style):
                unknown.add(f"para:{style}")
            add(" ")
        elif tag == "char":
            pass  # keep the words inside
        elif tag not in ("usx", "ms", "optbreak", "ref", "link", "table", "row", "cell"):
            unknown.add(tag)
        if not skip:
            add(el.text)
        for child in el:
            walk(child, skip)
            if not skip:
                add(child.tail)

    walk(root, False)
    flush()
    lines = [f"{name} {c}:{v}  {t}" for c, v, t in verses]
    return number, name, book_id, lines, unknown


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("inputs", nargs="+", help=".SFM/.usfm/.usx files or a folder")
    ap.add_argument("-o", "--out", required=True, help="output folder")
    args = ap.parse_args()

    files = []
    for p in args.inputs:
        if os.path.isdir(p):
            files += [os.path.join(p, f) for f in sorted(os.listdir(p)) if f.lower().endswith((".sfm", ".usfm", ".usx"))]
        else:
            files.append(p)
    os.makedirs(args.out, exist_ok=True)

    total_bytes, total_verses, done = 0, 0, 0
    for f in files:
        conv = convert_usx if f.lower().endswith(".usx") else convert_book
        try:
            number, name, book_id, lines, unknown = conv(f)
        except ValueError:
            # Front matter, glossary, deuterocanon ...: not one of the 66 books
            print(f"skipped {os.path.basename(f)} (not one of the 66 books)")
            continue
        done += 1
        out_name = f"{number:02d}_{name.replace(' ', '_')}.txt"
        out_path = os.path.join(args.out, out_name)
        data = ("\n".join(lines) + "\n").encode("utf-8")
        with open(out_path, "wb") as fh:
            fh.write(data)

        chapters = len({ln.split("  ", 1)[0].rsplit(" ", 1)[1].split(":")[0] for ln in lines})
        longest = max(lines, key=lambda s: len(s.encode("utf-8")))
        leftover = sum(1 for ln in lines if "\\" in ln)
        total_bytes += len(data)
        total_verses += len(lines)
        print(f"{out_name}: {chapters} chapters, {len(lines)} verses, {len(data) / 1024:.0f} KB")
        print(f"   longest verse: {longest.split('  ', 1)[0]} ({len(longest.encode('utf-8'))} bytes)")
        if leftover:
            print(f"   WARNING: {leftover} lines still contain a backslash (USFM code)")
        if unknown:
            print(f"   NOTE: unknown markers kept as text: {' '.join(sorted(unknown))}")
        if len(lines) > 10000:
            print("   WARNING: more than 10,000 verses (MAX_PAGES)")

    print(f"TOTAL: {done} books, {total_verses} verses, {total_bytes / 1024 / 1024:.2f} MB")


if __name__ == "__main__":
    sys.exit(main())
