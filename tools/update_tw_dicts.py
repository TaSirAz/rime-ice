#!/usr/bin/env python3
"""Generate Taiwan characters, words, readings and OpenCC tables.

Sources (pinned below): McBopomofo (MIT) and OpenCC (Apache-2.0).
Only the standard library is needed:  python tools/update_tw_dicts.py

Outputs
  cn_dicts/tw_chars.dict.yaml   Big5 characters/readings Rime Ice cannot produce
  cn_dicts/tw_words.dict.yaml   Taiwan words/readings Rime Ice cannot produce
  opencc/tw_ice.json + tw_*.txt s2tw that leaves genuine Taiwan words alone
"""
import argparse
import collections
import datetime
import itertools
import json
import re
import urllib.request
from pathlib import Path

MCB = "https://raw.githubusercontent.com/openvanilla/McBopomofo/154a5537b6e22cafc057d2f3b00674662d261b5c/Source/Data/"
OPENCC = "https://raw.githubusercontent.com/BYVoid/OpenCC/d2d21fda6606efb7b39bcc0225a8d2e567836651/data/dictionary/"
ROOT = Path(__file__).resolve().parents[1]
TONES = "ˊˇˋ˙"
# Forms OpenCC prefers -> forms Taiwan text normally uses; both stay selectable.
PREFERRED = {"溼": "濕", "祕": "秘", "蝨": "虱"}
# Default form of characters whose OpenCC default is rarely what Taiwan text means.
# Words that need the other form (贊成, 鍾愛, 抽籤) are kept as phrases.
DEFAULTS = {"赞": "讚", "钟": "鐘", "签": "簽", "雇": "雇", "岩": "岩", "霉": "霉"}
# Common but non-standard spellings that must not outrank the standard word.
WEIGHTS = {"部份": 100000}


def load(base, name):
    if base.startswith("https://"):
        with urllib.request.urlopen(base + name, timeout=60) as response:
            return response.read().decode("utf-8-sig").splitlines()
    return (Path(base) / name).read_text(encoding="utf-8-sig").splitlines()


def table(lines):
    rows = (x.split("\t") for x in lines if "\t" in x and not x.startswith("#"))
    return {k: v.split() for k, v in rows}


def rime_entries(name):
    """Yield (text, code or None) from a Rime dictionary body."""
    body = (ROOT / f"cn_dicts/{name}.dict.yaml").read_text(encoding="utf-8").split("\n...\n", 1)[1]
    for line in body.splitlines():
        if line and not line.startswith("#"):
            fields = line.split("\t")
            coded = len(fields) > 1 and re.match(r"[A-Za-z]", fields[1])
            yield fields[0], fields[1] if coded else None


def longest_keys(*dicts):
    size = collections.defaultdict(int)
    for key in itertools.chain(*dicts):
        size[key[0]] = max(size[key[0]], len(key))
    return size


class Converter:
    """Same longest-match order as tw_ice.json: keep, phrases, characters, variants."""

    def __init__(self, chars, phrases, variants, keep=()):
        self.chars, self.phrases, self.variants = chars, phrases, variants
        self.keep = set(keep)
        self.keep_size, self.size = longest_keys(self.keep), longest_keys(phrases)

    def __call__(self, text):
        i, out = 0, []
        while i < len(text):
            for n in range(min(self.keep_size.get(text[i], 0), len(text) - i), 1, -1):
                if text[i:i + n] in self.keep:
                    out.append(text[i:i + n])
                    break
            else:
                for n in range(min(self.size.get(text[i], 0), len(text) - i), 0, -1):
                    if text[i:i + n] in self.phrases:
                        part = self.phrases[text[i:i + n]][0]
                        break
                else:
                    n, part = 1, self.chars.get(text[i], [text[i]])[0]
                out.append("".join(self.variants.get(c, [c])[0] for c in part))
            i += n
        return "".join(out)

    def forms(self, char):
        """All candidates Rime offers for a single character."""
        return [v for c in self.chars.get(char, [char]) for v in self.variants.get(c, [c])]


def correct_phrases(chars, phrases, variants, vocabulary):
    """Apply DEFAULTS and offer the Taiwan spelling of words OpenCC spells differently."""
    before = Converter({k: list(v) for k, v in chars.items()}, dict(phrases), variants)
    for char, form in DEFAULTS.items():
        chars[char] = [form] + [x for x in chars[char] if x != form]
    after = Converter(chars, dict(phrases), variants)
    ambiguous = {c for c in chars if len(after.forms(c)) > 1}
    same = str.maketrans({k: v for pair in PREFERRED.items() for k, v in [pair]} | {"汙": "污", "脣": "唇"})
    for name in ("base", "ext", "tencent", "others"):
        for word, _ in rime_entries(name):
            if not 1 < len(word) < 6 or not ambiguous.intersection(word):
                continue
            old, new = before(word), after(word)
            if new != old and old in vocabulary and new not in vocabulary:
                phrases[word] = [old]
            elif new not in vocabulary:
                options = ("".join(x) for x in itertools.product(*(after.forms(c) for c in word)))
                found = [x for x in options if x in vocabulary and x.translate(same) != new.translate(same)]
                if found:
                    # 台 is the usual form; other spellings are offered second.
                    first = [x for x in found if x.replace("台", "臺") == new]
                    phrases[word] = list(dict.fromkeys([*first, new, *found]))


def write(path, text):
    path.write_bytes(text.encode("utf-8"))
    print(f"{path.relative_to(ROOT)}: {text.count(chr(10))} lines")


def write_dict(name, note, rows):
    rows = sorted(set(rows), key=lambda r: (r[1], -r[2], r[0]))
    write(ROOT / f"cn_dicts/{name}.dict.yaml", f'''# Rime dictionary
# encoding: utf-8
# {note}
# Generated by tools/update_tw_dicts.py; do not edit. Put manual words in tw_common.
# Derived from McBopomofo (MIT), see others/licenses/McBopomofo.txt

---
name: {name}
version: "{datetime.date.today().isoformat()}"
sort: by_weight
use_preset_vocabulary: false
columns: [text, code, weight]
...

''' + "".join(f"{t}\t{c}\t{w}\n" for t, c, w in rows))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--mcbopomofo", default=MCB, help="URL or directory of McBopomofo Source/Data")
    parser.add_argument("--opencc", default=OPENCC, help="URL or directory of OpenCC data/dictionary")
    args = parser.parse_args()

    readings = collections.defaultdict(list)  # 8105: char -> codes
    for text, code in rime_entries("8105"):
        readings[text].append(code)
    syllables = {c for codes in readings.values() for c in codes}

    occ = collections.Counter()
    for line in load(args.mcbopomofo, "phrase.occ"):
        fields = line.split()
        if len(fields) == 2 and fields[1].isdigit():
            occ[fields[0]] = int(fields[1])

    pinyin, big5 = {}, []
    for line in load(args.mcbopomofo, "BPMFBase.txt"):
        char, bpmf, roman, *_, charset = line.split()
        code = re.sub(r"\d", "", roman)
        code = {"lue": "lve", "nue": "nve"}.get(code, code)
        if code in syllables:
            pinyin[bpmf.strip(TONES)] = code
            if charset == "big5" and "\u4e00" <= char <= "\u9fff":
                big5.append((char, code))

    words = []
    for line in load(args.mcbopomofo, "BPMFMappings.txt"):
        word, *bpmf = line.split()
        codes = [pinyin.get(x.strip(TONES)) for x in bpmf]
        if len(word) > 1 and len(codes) == len(word) and all(codes):
            words.append((word, codes))
    vocabulary = {w for w, _ in words}

    st_chars = table(load(args.opencc, "STCharacters.txt"))
    st_phrases = table(load(args.opencc, "STPhrases.txt"))
    # Offer both variants; the one Taiwan text uses more often goes first.
    variants = {}
    for old, (new, *rest) in table(load(args.opencc, "TWVariants.txt")).items():
        order = [old, new, *rest] if occ[old] > occ[new] else [new, old, *rest]
        variants[old] = list(dict.fromkeys(order))
    for old, new in PREFERRED.items():
        variants[old] = [new, old]

    correct_phrases(st_chars, st_phrases, variants, vocabulary)
    plain = Converter(st_chars, st_phrases, variants)
    # Never let conversion hide a Big5 character completely; offer it last.
    for char in dict.fromkeys(c for c, _ in big5):
        if char in st_chars and char not in plain.forms(char):
            st_chars[char].append(char)
    keep = set()
    for word in vocabulary:
        other = plain(word)
        if other != word and (other not in vocabulary or occ[word] > occ[other]):
            keep.add(word)
    convert = Converter(st_chars, st_phrases, variants, keep)

    # What the existing dictionaries already produce, after conversion.
    coded, explicit, uncoded = set(), set(), set()
    for name in ("base", "ext", "tencent", "others", "tw_phrases", "tw_common"):
        for text, code in rime_entries(name):
            if code:
                # Uncoded entries cannot add readings to explicitly coded words.
                explicit.add(convert(text))
                if name != "others":  # its entries have no weight and rank last
                    coded.add((convert(text), code))
            else:
                uncoded.add(convert(text))
    char_out = {(f, code) for c, codes in readings.items() for code in codes for f in convert.forms(c)}
    reachable = {c for c, _ in char_out}

    char_rows = []
    for char, code in big5:
        if (char, code) not in char_out:
            # New characters rank by use; extra readings always stay at the end.
            weight = max(10, min(300000, 300 * occ[char])) if char not in reachable else 5
            char_rows.append((char, code, weight))

    texts = explicit | uncoded
    word_rows, unreachable = [], 0
    for word, codes in words:
        code = " ".join(codes)
        if convert(word) != word:
            unreachable += 1
            continue
        if (word, code) in coded:
            continue
        if word in uncoded and word not in explicit and all((c, k) in char_out for c, k in zip(word, codes)):
            continue
        n = occ[word]
        # Alternative readings of known words must not displace common homophones.
        weight = max(10, min(100000, 100 * n)) if word in texts else max(100, min(2000000, 300 * n))
        word_rows.append((word, code, WEIGHTS.get(word, weight)))

    write_dict("tw_chars", "Big5 characters and Taiwan readings missing from 8105.", char_rows)
    write_dict("tw_words", "Taiwan words and readings missing from the Rime Ice dictionaries.", word_rows)

    def rows(d):
        return "".join(f"{k}\t{' '.join(v)}\n" for k, v in sorted(d.items()))

    write(ROOT / "opencc/tw_st_characters.txt", rows(st_chars))
    write(ROOT / "opencc/tw_st_phrases.txt", rows(st_phrases))
    write(ROOT / "opencc/tw_variants.txt", rows(variants))
    write(ROOT / "opencc/tw_keep.txt", rows(
        # 臺 stays selectable after 台.
        {w: [w, plain(w)] if w.replace("台", "臺") == plain(w) else [w] for w in keep}))

    def text_dict(name):
        return {"type": "text", "file": f"tw_{name}.txt"}

    def group(*names):
        return {"type": "group", "dicts": [text_dict(n) for n in names]}

    config = {
        "name": "Simplified to Taiwan Traditional, keeping genuine Taiwan words",
        "segmentation": {"type": "mmseg", "dict": group("keep", "st_phrases")},
        "conversion_chain": [
            {"dict": group("keep", "st_phrases", "st_characters")},
            {"dict": group("keep", "variants")},
        ],
    }
    write(ROOT / "opencc/tw_ice.json", json.dumps(config, ensure_ascii=False, indent=2) + "\n")
    print(f"kept words: {len(keep)}; words still converted to another form: {unreachable}")


if __name__ == "__main__":
    main()
