#!/usr/bin/env python3
"""Build and validate the offline Speaking & Writing lesson packs.

Source (authoring) files live in content/:
  content/topics.txt          topic families           code | name_en | name_vi | area | icon
  content/sources.txt         sources & forecast periods
  content/lexicon/*.lex       keyword / phrase lexicon (one definition per phrase, shared by all lessons)
  content/speaking/*.lsn      Speaking lessons (P1, P2, P3)
  content/writing/*.lsn       Writing lessons (T1, T2)
  content/forecast/*.lsn      forecast / recent-topic lessons (any kind)

Output:
  assets/content/packs/*.json             bundled content packs (imported by the app into lessons.db)
  assets/content/manifest.json            list of bundled packs + versions
  release/content/content_report.json     machine-readable validation report
  docs/SPEAKING_WRITING_CONTENT_REPORT.md human-readable report

A lesson only counts as COMPLETE when every required field for its kind is present and passes the checks
below. Incomplete lessons are reported and NOT shipped (unless --allow-incomplete).

Usage: python tools/content/build_content.py [--check] [--allow-incomplete]
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import re
import sqlite3
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CONTENT = ROOT / "content"
OUT_PACKS = ROOT / "assets" / "content" / "packs"
VOCAB_DB = ROOT / "assets" / "db" / "vocab.db"

PACK_FORMAT = "ielts-lesson-pack"
PACK_SCHEMA = 1

# Bump a pack's version whenever its content changes (the app re-imports a bundled pack when its version grows).
PACK_VERSIONS = {"speaking-core": 1, "writing-core": 1, "forecast-2026-q4": 1}
PACK_TITLES = {
    "speaking-core": ("IELTS Speaking – bài học cốt lõi", "Core Speaking lessons"),
    "writing-core": ("IELTS Academic Writing – bài học cốt lõi", "Core Academic Writing lessons"),
    "forecast-2026-q4": ("Dự đoán & chủ đề gần đây (09/2026 – 04/2027)", "Forecast & recent topics (Sep 2026 – Apr 2027)"),
}
PACK_PUBLISHED = "2026-11-30"

KINDS = {"P1", "P2", "P3", "T1", "T2"}
T1_TYPES = {"line", "bar", "pie", "table", "mixed", "process", "map", "multi"}
T2_TYPES = {"opinion", "discuss", "advdis", "problem", "cause", "twopart", "posneg", "mixed"}
P3_TYPES = {"opinion", "compare", "cause", "solution", "predict", "evaluate", "explain", "hypothetical"}
SOURCE_CLASSES = {"original", "official", "reported", "prediction"}
MAP_KINDS = {"building", "residential", "shop", "green", "water", "road", "parking", "school", "sport", "farm", "industry", "facility"}
LEX_TYPES = {"word", "phrase", "collocation", "idiom", "phrasal", "linking", "structure", "expression"}

REPEATABLE = {
    "idea", "dir", "plan", "gram", "alt", "mis", "prac", "bullet", "altstory", "persp", "feat", "compare",
    "para", "parans", "derived", "notes",
}
BLOCK = {"ans", "chart"}
SINGLE = {
    "topic", "title", "q", "vi", "src", "period", "qtype", "ask", "why", "follow", "story", "prep", "frame",
    "counter", "overview", "omit", "thesis", "fc_title", "fc_note", "level", "title_vi",
}
ALL_KEYS = REPEATABLE | BLOCK | SINGLE

KEY_RE = re.compile(r"^([a-z_]+):\s?(.*)$")
MARK_RE = re.compile(r"\[\[([^\]|]+?)(?:\|([^\]]+?))?\]\]")
ROLE_RE = re.compile(r"^\{(thesis|topic|overview|intro|conclusion)\}\s*")
# Numbers count as words in IELTS (and in the app's word counter).
WORD_RE = re.compile(r"[A-Za-z0-9][A-Za-z0-9'’.,%-]*")


def norm_key(s: str) -> str:
    s = s.lower().replace("’", "'")
    s = re.sub(r"[^a-z0-9' ]+", " ", s)
    return re.sub(r"\s+", " ", s).strip()


def strip_marks(s: str) -> str:
    s = ROLE_RE.sub("", s)
    return MARK_RE.sub(lambda m: m.group(1), s)


def words(s: str) -> int:
    return len(WORD_RE.findall(strip_marks(s)))


def fingerprint(kind: str, q: str) -> str:
    return hashlib.sha1(f"{kind[0]}|{norm_key(q)}".encode()).hexdigest()[:16]


# ---------------------------------------------------------------------------------------------- parsing
class ParseError(Exception):
    pass


def parse_kv_file(path: Path, header_re: re.Pattern):
    """Generic parser: records start with a header line; then `key: value` lines; block keys take following lines."""
    records = []
    cur = None
    block_key = None
    for ln, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        line = raw.rstrip()
        if line.startswith("#!") or (line.startswith("//")):
            continue
        h = header_re.match(line)
        if h:
            cur = {"_hdr": h.groups(), "_file": path.name, "_line": ln, "_fields": defaultdict(list)}
            records.append(cur)
            block_key = None
            continue
        if cur is None:
            if line.strip():
                raise ParseError(f"{path.name}:{ln}: content before first header")
            continue
        m = KEY_RE.match(line)
        if m and m.group(1) in ALL_KEYS | {"type", "en", "ex", "use", "col", "syn", "pat", "ipa", "forms"}:
            key, val = m.group(1), m.group(2)
            if key in BLOCK:
                block_key = key
                cur["_fields"][key].append([])
                if val.strip():
                    cur["_fields"][key][-1].append(val)
            else:
                block_key = None
                cur["_fields"][key].append(val.strip())
            continue
        if block_key:
            cur["_fields"][block_key][-1].append(line)
        elif line.strip():
            raise ParseError(f"{path.name}:{ln}: unexpected line outside a field: {line[:60]}")
    return records


def split3(val: str, n: int, sep: str = "|"):
    parts = [p.strip() for p in val.split(sep)]
    while len(parts) < n:
        parts.append("")
    return parts[: n - 1] + [sep.join(parts[n - 1 :]).strip() if len(parts) > n else parts[n - 1]]


# ---------------------------------------------------------------------------------------------- loaders
def load_topics():
    topics = {}
    for ln, raw in enumerate((CONTENT / "topics.txt").read_text(encoding="utf-8").splitlines(), 1):
        if not raw.strip() or raw.startswith("#"):
            continue
        code, en, vi, area, icon = [p.strip() for p in raw.split("|")]
        topics[code] = {"code": code, "en": en, "vi": vi, "area": area, "icon": icon}
    return topics


def load_sources():
    sources, periods = {}, {}
    for raw in (CONTENT / "sources.txt").read_text(encoding="utf-8").splitlines():
        if not raw.strip() or raw.startswith("#"):
            continue
        kind, rest = raw.split(":", 1)
        parts = [p.strip() for p in rest.split("|")]
        if kind == "source":
            sid, name, url, cls, published, verified, rights, note = parts
            if cls not in SOURCE_CLASSES:
                raise ParseError(f"source {sid}: bad class {cls}")
            sources[sid] = dict(id=sid, name=name, url=url, cls=cls, published=published, verified=verified, rights=rights, note=note)
        elif kind == "period":
            code, en, vi, start, end, status = parts
            periods[code] = dict(code=code, en=en, vi=vi, start=start, end=end, status=status)
    return sources, periods


def load_lexicon(errors):
    lex = {}
    hdr = re.compile(r"^@\s+(.+?)\s*$")
    for path in sorted((CONTENT / "lexicon").glob("*.lex")):
        for r in parse_kv_file(path, hdr):
            phrase = r["_hdr"][0]
            key = norm_key(phrase)
            f = r["_fields"]
            g = lambda k: (f.get(k) or [""])[0]
            where = f"{path.name}:{r['_line']}"
            if key in lex:
                errors.append(f"lexicon duplicate '{phrase}' ({where} and {lex[key]['_where']})")
                continue
            e = {
                "key": key, "phrase": phrase, "type": g("type") or "phrase", "vi": g("vi"), "en": g("en"),
                "use": g("use"), "col": [c.strip() for c in g("col").split(";") if c.strip()],
                "syn": [c.strip() for c in g("syn").split(";") if c.strip()], "pat": g("pat"), "mis": g("mis"),
                "ipa": g("ipa"), "ex": None, "_where": where,
                "forms": [norm_key(x) for x in g("forms").split(";") if x.strip()],
            }
            ex = g("ex")
            if ex:
                if "||" not in ex:
                    errors.append(f"{where}: lexicon example for '{phrase}' lacks ' || ' Vietnamese translation")
                else:
                    a, b = [x.strip() for x in ex.split("||", 1)]
                    e["ex"] = [a, b]
            if e["type"] not in LEX_TYPES:
                errors.append(f"{where}: unknown lexicon type '{e['type']}'")
            for req in ("vi", "en"):
                if not e[req]:
                    errors.append(f"{where}: lexicon '{phrase}' missing {req}")
            if not e["ex"]:
                errors.append(f"{where}: lexicon '{phrase}' missing example (ex: EN || VI)")
            lex[key] = e
    alias = {}
    for e in lex.values():
        for fkey in e["forms"]:
            if fkey in lex and fkey != e["key"]:
                errors.append(f"{e['_where']}: form '{fkey}' collides with lexicon entry")
            elif fkey in alias and alias[fkey] != e["key"]:
                errors.append(f"{e['_where']}: form '{fkey}' also a form of '{alias[fkey]}'")
            alias[fkey] = e["key"]
    ALIAS.clear()
    ALIAS.update(alias)
    return lex


ALIAS: dict = {}


def resolve(key: str) -> str:
    return ALIAS.get(key, key)


def parse_answer(blocks, where, errors):
    """ans: block -> list of paragraphs, each a list of sentence dicts."""
    paras, cur = [], []
    if not blocks:
        return paras
    for line in blocks[0]:
        if not line.strip():
            if cur:
                paras.append(cur)
                cur = []
            continue
        parts = [p.strip() for p in line.split("||")]
        if len(parts) < 2 or not parts[0] or not parts[1]:
            errors.append(f"{where}: answer sentence without Vietnamese translation: {line[:70]}")
            continue
        en = parts[0]
        role = None
        rm = ROLE_RE.match(en)
        if rm:
            role = rm.group(1)
            en = ROLE_RE.sub("", en)
        s = {"en": en, "vi": parts[1]}
        if len(parts) > 2 and parts[2]:
            s["note"] = parts[2]
        if role:
            s["role"] = role
        cur.append(s)
    if cur:
        paras.append(cur)
    return paras


def load_lessons(errors):
    lessons = []
    hdr = re.compile(r"^###\s+(P1|P2|P3|T1|T2)\s+([a-z0-9][a-z0-9_-]*)\s*$")
    for sub in ("forecast", "speaking", "writing"):  # forecast first: a new core lesson can never displace a sourced one
        for path in sorted((CONTENT / sub).glob("*.lsn")):
            try:
                recs = parse_kv_file(path, hdr)
            except ParseError as e:
                errors.append(str(e))
                continue
            for r in recs:
                kind, lid = r["_hdr"]
                f = r["_fields"]
                where = f"{path.name}:{r['_line']} [{lid}]"
                one = lambda k: (f.get(k) or [""])[0]
                L = {"id": lid, "kind": kind, "_where": where, "_dir": sub}
                for k in SINGLE:
                    if f.get(k):
                        if len(f[k]) > 1:
                            errors.append(f"{where}: field '{k}' given {len(f[k])} times")
                        L[k] = one(k)
                L["src"] = [s.strip() for s in L.get("src", "orig").split(",") if s.strip()]
                L["period"] = [s.strip() for s in L.get("period", "").split(",") if s.strip()]
                L["ideas"] = f.get("idea", [])
                L["dirs"] = [split3(v, 2) for v in f.get("dir", [])]
                L["plan"] = [split3(v, 2) for v in f.get("plan", [])]
                L["gram"] = [split3(v, 3) for v in f.get("gram", [])]
                L["alt"] = f.get("alt", [])
                L["mis"] = f.get("mis", [])
                L["prac"] = f.get("prac", [])
                L["bullets"] = [split3(v, 2, "||") for v in f.get("bullet", [])]
                L["altstory"] = f.get("altstory", [])
                L["persp"] = f.get("persp", [])
                L["feat"] = f.get("feat", [])
                L["compare"] = f.get("compare", [])
                L["notes"] = f.get("notes", [])
                L["bodydev"] = [split3(v, 6) for v in f.get("para", [])]
                L["parans"] = f.get("parans", [])
                L["derived"] = f.get("derived", [])
                if "follow" in L:
                    L["follow"] = split3(L["follow"], 2, "||")
                L["paras"] = parse_answer(f.get("ans"), where, errors)
                if f.get("chart"):
                    txt = "\n".join(f["chart"][0])
                    try:
                        L["chart"] = json.loads(txt)
                    except json.JSONDecodeError as e:
                        errors.append(f"{where}: chart JSON invalid: {e}")
                lessons.append(L)
    return lessons


# ---------------------------------------------------------------------------------------------- validation
def numbers_in(text: str):
    t = strip_marks(text)
    t = re.sub(r"(\d),(\d{3})", r"\1\2", t)
    return [float(x) for x in re.findall(r"(?<![\w.])(\d+(?:\.\d+)?)", t)]


def chart_values(ch, out: set, years: set):
    t = ch.get("type")
    if t in ("multi", "mixed"):
        for c in ch.get("charts", []):
            chart_values(c, out, years)
        return
    for x in ch.get("x", []):
        if isinstance(x, (int, float)):
            years.add(float(x))
        elif isinstance(x, str) and re.fullmatch(r"\d{4}", x):
            years.add(float(x))
    for s in ch.get("series", []):
        out.update(float(v) for v in s.get("values", []) if v is not None)
        if re.fullmatch(r"\d{4}", str(s.get("name", ""))):
            years.add(float(s["name"]))
    for c in ch.get("charts", []):
        if re.fullmatch(r"\d{4}", str(c.get("title", ""))):
            years.add(float(c["title"]))
        for sl in c.get("slices", []):
            out.add(float(sl["value"]))
    for row in ch.get("rows", []):
        for v in row[1:]:
            if isinstance(v, (int, float)):
                out.add(float(v))
    for col in ch.get("columns", []):
        if re.fullmatch(r"\d{4}", str(col)):
            years.add(float(col))
    for m in ch.get("maps", []):
        if re.fullmatch(r"\d{4}", str(m.get("title", ""))):
            years.add(float(m["title"]))
    for c in ch.get("categories", []):
        if re.fullmatch(r"\d{4}", str(c)):
            years.add(float(c))
    for k in ("years",):
        for y in ch.get(k, []):
            years.add(float(y))
    for s in ch.get("stages", []):  # numbers written in process stages are part of the visual
        for txt in (s.get("label", ""), s.get("detail", "")):
            out.update(float(x) for x in re.findall(r"(?<![\w.])(\d+(?:\.\d+)?)", str(txt)))


def validate_chart(ch, where, errors):
    t = ch.get("type")
    if t not in {"line", "bar", "pie", "table", "process", "map", "multi"}:
        errors.append(f"{where}: chart type '{t}' unknown")
        return
    if t == "line":
        xs = ch.get("x", [])
        for s in ch.get("series", []):
            if len(s.get("values", [])) != len(xs):
                errors.append(f"{where}: line series '{s.get('name')}' has {len(s.get('values', []))} values for {len(xs)} x points")
    elif t == "bar":
        cats = ch.get("categories", [])
        for s in ch.get("series", []):
            if len(s.get("values", [])) != len(cats):
                errors.append(f"{where}: bar series '{s.get('name')}' length mismatch")
    elif t == "pie":
        for c in ch.get("charts", []):
            tot = sum(float(s["value"]) for s in c.get("slices", []))
            if abs(tot - 100) > 0.6 and ch.get("unit", "%") == "%":
                errors.append(f"{where}: pie '{c.get('title')}' sums to {tot}, not 100")
    elif t == "table":
        n = len(ch.get("columns", []))
        for row in ch.get("rows", []):
            if len(row) != n:
                errors.append(f"{where}: table row {row[0]} has {len(row)} cells, expected {n}")
    elif t == "process":
        if len(ch.get("stages", [])) < 4:
            errors.append(f"{where}: process needs at least 4 stages")
    elif t == "map":
        if len(ch.get("maps", [])) < 1:
            errors.append(f"{where}: map has no panels")
        for m in ch.get("maps", []):
            for ft in m.get("features", []):
                if ft.get("kind", "building") not in MAP_KINDS:
                    errors.append(f"{where}: map feature '{ft.get('label')}' has unsupported kind '{ft.get('kind')}' (use one of {sorted(MAP_KINDS)})")
                for k in ("x", "y", "w", "h"):
                    v = ft.get(k)
                    if not isinstance(v, (int, float)) or v < 0 or v > 100:
                        errors.append(f"{where}: map feature '{ft.get('label')}' bad {k}")
    elif t == "multi":
        for c in ch.get("charts", []):
            validate_chart(c, where, errors)


MISSING = defaultdict(list)


def canonical_marks(text: str) -> str:
    """Rewrites [[surface]] / [[surface|form]] markers to [[surface|canonical-key]] (only when they differ)."""
    def rep(m):
        surface = m.group(1)
        key = resolve(norm_key(m.group(2) or surface))
        return f"[[{surface}]]" if key == norm_key(surface) else f"[[{surface}|{key}]]"
    return MARK_RE.sub(rep, text)


def validate(lessons, lex, topics, sources, periods):
    """Returns (complete_lessons, problems_by_lesson)."""
    problems = {}
    complete = []
    seen_fp = {}
    seen_id = {}
    used_keys = Counter()
    for L in lessons:
        p = []
        k = L["kind"]
        w = L["_where"]
        if L["id"] in seen_id:
            p.append(f"duplicate id (also {seen_id[L['id']]})")
        seen_id[L["id"]] = w
        for req in ("topic", "q", "vi"):
            if not L.get(req):
                p.append(f"missing {req}")
        if L.get("topic") and L["topic"] not in topics:
            p.append(f"unknown topic {L['topic']}")
        for s in L["src"]:
            if s not in sources:
                p.append(f"unknown source {s}")
        for per in L["period"]:
            if per not in periods:
                p.append(f"unknown period {per}")
        if any(sources.get(s, {}).get("cls") in ("reported", "prediction") for s in L["src"]):
            if not L["period"]:
                p.append("forecast/reported lesson needs period")
            if not L.get("fc_title") or not L.get("fc_note"):
                p.append("forecast/reported lesson needs fc_title and fc_note")
        fp = fingerprint(k, L.get("q", ""))
        L["fp"] = fp
        if fp in seen_fp:
            p.append(f"duplicate question (same as {seen_fp[fp]})")
        seen_fp[fp] = L["id"]
        sentences = [s for para in L["paras"] for s in para]
        ans_words = sum(words(s["en"]) for s in sentences)
        L["_words"] = ans_words
        keys = []
        for s in sentences:
            for m in MARK_RE.finditer(s["en"]):
                key = resolve(norm_key(m.group(2) or m.group(1)))
                keys.append(key)
                if key not in lex:
                    MISSING[key].append(L["id"])
                    p.append(f"keyword not in lexicon: '{m.group(2) or m.group(1)}'")
            if "[[" in s["vi"]:
                p.append("keyword marker inside Vietnamese text")
            if s["en"].count("[[") != s["en"].count("]]"):
                p.append(f"unbalanced marker: {s['en'][:50]}")
        L["kw"] = list(dict.fromkeys(keys))
        used_keys.update(set(keys))
        nkw = len(L["kw"])

        def need(cond, msg):
            if not cond:
                p.append(msg)

        common_min = {"ask": 1}
        need(L.get("ask"), "missing ask (task analysis)")
        need(L.get("why"), "missing why (why the answer works)")
        need(len(L["gram"]) >= (1 if k in ("P1", "P3") else 2), "too few gram entries")
        need(all(g[0] and g[1] for g in L["gram"]), "gram entry lacks pattern or explanation")
        need(len(L["mis"]) >= (1 if k[0] == "P" else 2), "too few common mistakes")
        need(len(L["prac"]) >= 1, "missing practice task")
        need(len(sentences) > 0, "missing model answer")
        if k == "P1":
            need(len(L["ideas"]) >= 2, "P1 needs >=2 ideas")
            need(len(L["dirs"]) >= 2, "P1 needs >=2 answer directions")
            need(len(L["plan"]) >= 2, "P1 needs >=2 plan steps")
            need(len(L["alt"]) >= 1, "P1 needs alternative expressions")
            need(30 <= ans_words <= 120, f"P1 answer length {ans_words} words (expected 30-120)")
            need(nkw >= 2, f"P1 needs >=2 keywords (has {nkw})")
        elif k == "P2":
            need(L.get("title"), "P2 needs title")
            need(len(L["bullets"]) >= 3 and all(b[0] and b[1] for b in L["bullets"]), "P2 needs >=3 bilingual bullets")
            need(L.get("story"), "P2 needs suggested story")
            need(L.get("prep"), "P2 needs one-minute planning guidance")
            need(len(L["notes"]) >= 1, "P2 needs keyword planning notes")
            need(len(L["plan"]) >= 4, "P2 needs >=4 plan steps")
            need(len(L["altstory"]) >= 1, "P2 needs alternative story approaches")
            need(len(L["alt"]) >= 1, "P2 needs alternative expressions")
            need(ans_words >= 220, f"P2 answer too short ({ans_words} words, need >=220)")
            need(nkw >= 6, f"P2 needs >=6 keywords (has {nkw})")
        elif k == "P3":
            need(L.get("qtype") in P3_TYPES, f"P3 qtype '{L.get('qtype')}' invalid")
            need(len(L["ideas"]) >= 2, "P3 needs >=2 ideas")
            need(len(L["persp"]) >= 1, "P3 needs perspectives")
            need(L.get("frame"), "P3 needs framework")
            need(len(L["plan"]) >= 3, "P3 needs >=3 plan steps")
            need(L.get("counter"), "P3 needs counterargument")
            need(80 <= ans_words <= 230, f"P3 answer length {ans_words} (expected 80-230)")
            need(nkw >= 4, f"P3 needs >=4 keywords (has {nkw})")
        elif k == "T1":
            need(L.get("title"), "T1 needs title")
            need(L.get("qtype") in T1_TYPES, f"T1 qtype '{L.get('qtype')}' invalid")
            need("chart" in L, "T1 needs chart data")
            need(len(L["feat"]) >= 2, "T1 needs >=2 key features")
            need(len(L["compare"]) >= 1, "T1 needs comparisons")
            need(L.get("overview"), "T1 needs overview planning")
            need(len(L["plan"]) >= 3, "T1 needs >=3 plan steps")
            need(len(L["paras"]) >= 3, "T1 answer needs >=3 paragraphs")
            need(ans_words >= 150, f"T1 answer too short ({ans_words} words)")
            need(any(s.get("role") == "overview" for s in sentences), "T1 answer lacks {overview} sentence")
            need(all(s.get("note") for s in sentences), "T1 needs commentary on every sentence")
            need(nkw >= 6, f"T1 needs >=6 keywords (has {nkw})")
            need(len(L["parans"]) >= len(L["paras"]), "T1 needs paragraph analysis (parans) for every paragraph")
            if "chart" in L:
                ce = []
                validate_chart(L["chart"], w, ce)
                p.extend(ce)
                vals, years = set(), set()
                chart_values(L["chart"], vals, years)
                allowed = set(vals) | set(years)
                for d in L["derived"]:
                    try:
                        allowed.add(float(d.split("=")[0].strip()))
                    except ValueError:
                        p.append(f"bad derived entry '{d}'")
                for s in sentences:
                    for n in numbers_in(s["en"]):
                        if n not in allowed and not any(abs(n - v) < 1e-9 for v in allowed):
                            p.append(f"number {n:g} in answer not found in chart data/derived: '{strip_marks(s['en'])[:60]}'")
        elif k == "T2":
            need(L.get("title"), "T2 needs title")
            need(L.get("qtype") in T2_TYPES, f"T2 qtype '{L.get('qtype')}' invalid")
            need(len(L["ideas"]) >= 2, "T2 needs >=2 argument directions")
            need(L.get("thesis"), "T2 needs thesis development")
            need(len(L["plan"]) >= 4, "T2 needs >=4 outline steps")
            need(len(L["bodydev"]) >= 2 and all(all(x for x in b) for b in L["bodydev"]), "T2 needs >=2 complete body-paragraph developments")
            need(len(L["paras"]) >= 4, "T2 essay needs >=4 paragraphs")
            need(len(L["parans"]) >= len(L["paras"]), "T2 needs analysis for every paragraph")
            need(ans_words >= 250, f"T2 essay too short ({ans_words} words)")
            need(any(s.get("role") == "thesis" for s in sentences), "T2 essay lacks {thesis} sentence")
            need(sum(1 for s in sentences if s.get("role") == "topic") >= 2, "T2 essay needs >=2 {topic} sentences")
            need(all(s.get("note") for s in sentences), "T2 needs commentary on every sentence")
            need(nkw >= 8, f"T2 needs >=8 keywords (has {nkw})")
            need(len(L["alt"]) >= 3, "T2 needs >=3 paraphrasing techniques (alt: original => paraphrase)")
        if p:
            problems[L["id"]] = p
        else:
            complete.append(L)
    return complete, problems, used_keys


# ---------------------------------------------------------------------------------------------- vocab linking
def link_vocab(lex):
    if not VOCAB_DB.exists():
        return 0
    con = sqlite3.connect(str(VOCAB_DB))
    rows = con.execute("SELECT id, headword_norm, entry_type FROM vocabulary_entries ORDER BY freq_rank IS NULL, freq_rank").fetchall()
    con.close()
    by = {}
    for i, hw, et in rows:
        by.setdefault(norm_key(hw), i)
    n = 0
    for e in lex.values():
        eid = by.get(e["key"])
        if eid is not None:
            e["entry_id"] = eid
            n += 1
    return n


# ---------------------------------------------------------------------------------------------- output
LESSON_OUT_KEYS = [
    "id", "kind", "topic", "title", "title_vi", "q", "vi", "qtype", "src", "period", "fc_title", "fc_note", "level",
    "ask", "ideas", "dirs", "plan", "paras", "kw", "why", "gram", "alt", "mis", "prac", "bullets", "follow", "story",
    "prep", "notes", "altstory", "persp", "frame", "counter", "chart", "feat", "compare", "overview", "omit", "thesis",
    "bodydev", "parans", "fp",
]


def lesson_out(L):
    L = dict(L)
    L["paras"] = [[dict(s, en=canonical_marks(s["en"])) for s in para] for para in L["paras"]]
    o = {}
    for k in LESSON_OUT_KEYS:
        v = L.get(k)
        if v in (None, "", [], {}):
            continue
        o[k] = v
    o["words"] = L["_words"]
    return o


RETIRED_FILE = CONTENT / "retired.json"


def load_retired(errors, complete):
    """Lessons that shipped in an earlier build and were later removed.

    User data (progress, recordings, drafts, saved phrases) refers to lessons by id, so a removed id must stay
    known: the app shows the original question for history entries instead of a broken link. Every id that is in
    the currently bundled packs but no longer produced must be listed here (checked below)."""
    retired = []
    if RETIRED_FILE.exists():
        try:
            retired = json.loads(RETIRED_FILE.read_text(encoding="utf-8"))
        except ValueError as e:
            errors.append(f"content/retired.json: invalid JSON ({e})")
            return []
    active = {L["id"] for L in complete}
    seen = set()
    for r in retired:
        rid = r.get("id")
        if not rid or r.get("kind") not in ("P1", "P2", "P3", "T1", "T2") or not r.get("q"):
            errors.append(f"content/retired.json: entry needs id, kind (P1–T2) and q: {r}")
            continue
        if rid in active:
            errors.append(f"content/retired.json: '{rid}' is retired but still an active lesson id")
        if rid in seen:
            errors.append(f"content/retired.json: duplicate id '{rid}'")
        seen.add(rid)
    # Guard: an id shipped in the currently bundled packs must not silently disappear.
    for path in sorted(OUT_PACKS.glob("*.json")):
        try:
            shipped = json.loads(path.read_text(encoding="utf-8"))
        except ValueError:
            continue
        for L in shipped.get("lessons", []):
            if L["id"] not in active and L["id"] not in seen:
                errors.append(
                    f"lesson id '{L['id']}' shipped in {path.name} but is no longer produced: restore it, or add it to "
                    "content/retired.json (id, kind, q, vi) so user history keeps its title"
                )
    return retired


def pack_for(L, sources):
    if any(sources[s]["cls"] in ("reported", "prediction") for s in L["src"]):
        return "forecast-2026-q4"
    return "speaking-core" if L["kind"].startswith("P") else "writing-core"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="validate only, do not write packs")
    ap.add_argument("--allow-incomplete", action="store_true")
    ap.add_argument("--quiet", action="store_true")
    ap.add_argument("--missing", action="store_true", help="list every keyword missing from the lexicon")
    args = ap.parse_args()

    errors = []
    topics = load_topics()
    sources, periods = load_sources()
    lex = load_lexicon(errors)
    lessons = load_lessons(errors)
    complete, problems, used = validate(lessons, lex, topics, sources, periods)
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import quality_audit

    blocking, warnings, qstats = quality_audit.audit(lessons, lex, strip_marks, words)
    for lid, msgs in blocking.items():
        problems.setdefault(lid, []).extend(msgs)
    complete = [L for L in complete if L["id"] not in blocking]
    used = Counter(k for L in complete for k in set(L["kw"]))
    linked = link_vocab(lex)
    if args.missing:
        for k, ids in sorted(MISSING.items()):
            print(f"MISSING {k}  <- {', '.join(sorted(set(ids)))}")
        print(f"{len(MISSING)} missing keys")

    unused = sorted(k for k in lex if k not in used)
    retired = load_retired(errors, complete)
    shipped_keys = set()
    for path in sorted(OUT_PACKS.glob("*.json")):
        try:
            shipped_keys |= {e["key"] for e in json.loads(path.read_text(encoding="utf-8")).get("lexicon", [])}
        except ValueError:
            pass
    for k in sorted(shipped_keys - set(lex)):
        errors.append(f"keyword '{k}' is in the bundled packs (users may have saved it) but missing from content/lexicon")
    kept_unused = [k for k in unused if k in shipped_keys]
    kinds = Counter(L["kind"] for L in complete)
    kinds_all = Counter(L["kind"] for L in lessons)
    forecast = [L for L in complete if any(sources[s]["cls"] in ("reported", "prediction") for s in L["src"])]
    topic_dist = defaultdict(Counter)
    for L in complete:
        topic_dist[L["topic"]][L["kind"]] += 1
    t1_types = Counter(L.get("qtype") for L in complete if L["kind"] == "T1")
    t2_types = Counter(L.get("qtype") for L in complete if L["kind"] == "T2")
    sent_total = sum(len(s) for L in complete for s in L["paras"])

    report = {
        "generated": dt.datetime.now().isoformat(timespec="seconds"),
        "lessons_parsed": dict(kinds_all),
        "lessons_complete": dict(kinds),
        "lessons_incomplete": {k: v for k, v in problems.items()},
        "forecast_complete": len(forecast),
        "forecast_by_kind": dict(Counter(L["kind"] for L in forecast)),
        "lexicon_entries": len(lex),
        "lexicon_linked_to_vocab_db": linked,
        "lexicon_unused": len(unused),
        "keywords_used_distinct": len(used),
        "keyword_occurrences": sum(len(L["kw"]) for L in complete),
        "bilingual_sentences": sent_total,
        "topics_with_content": len(topic_dist),
        "topic_distribution": {t: dict(c) for t, c in sorted(topic_dist.items())},
        "t1_types": dict(t1_types),
        "t2_types": dict(t2_types),
        "file_errors": errors,
    }
    targets = {"P1": 250, "P2": 100, "P3": 150, "T1": 60, "T2": 120}

    if not args.quiet:
        print("Complete lessons:", dict(kinds), "of parsed", dict(kinds_all))
        for k, t in targets.items():
            print(f"  {k}: {kinds.get(k, 0)}/{t}")
        print(f"Forecast lessons: {len(forecast)}  Lexicon: {len(lex)} (linked to vocab DB: {linked}, unused: {len(unused)})")
        for e in errors[:60]:
            print("ERROR", e)
        for lid, ps in list(problems.items())[:80]:
            print("INCOMPLETE", lid, "->", "; ".join(ps[:6]))

    (ROOT / "release" / "content").mkdir(parents=True, exist_ok=True)
    (ROOT / "release" / "content" / "content_report.json").write_text(json.dumps(report, ensure_ascii=False, indent=1), encoding="utf-8")
    write_markdown_report(report, targets, sources, periods, forecast)
    report["quality_warnings"] = len(warnings)
    report["quality_stats"] = dict(qstats)
    (ROOT / "release" / "content" / "content_report.json").write_text(json.dumps(dict(report, warnings=warnings), ensure_ascii=False, indent=1), encoding="utf-8")
    quality_audit.write_docs(ROOT, report, complete, lessons, warnings, qstats, targets, problems, topics)
    if not args.quiet:
        print(f"Quality warnings: {len(warnings)} {dict(qstats)}")
        if args.missing:  # authoring aid: what to clean up or review
            for lid, kind, msg in warnings:
                print("WARN", lid, kind, msg)
            if unused:
                print("UNUSED lexicon entries:", "; ".join(unused))
            if kept_unused:
                print("  (still shipped, no lesson uses them, kept for saved phrases):", "; ".join(kept_unused))

    fatal = bool(errors) or (problems and not args.allow_incomplete)
    if args.check:
        return 1 if fatal else 0
    if errors:
        print("Not writing packs: fix file errors first.")
        return 1

    OUT_PACKS.mkdir(parents=True, exist_ok=True)
    # Pack versions bump automatically when a pack's content changes, so an app that already has
    # an older build of the pack re-imports it (versions only ever grow).
    prev = {}
    man_path = ROOT / "assets" / "content" / "manifest.json"
    if man_path.exists():
        for m in json.loads(man_path.read_text(encoding="utf-8")).get("packs", []):
            prev[m["id"]] = m
    by_pack = defaultdict(list)
    for L in complete:
        by_pack[pack_for(L, sources)].append(L)
    # Keywords a user may have saved must keep their definition: every key shipped in the currently bundled packs
    # stays in the same pack's lexicon even when no lesson uses it any more.
    prev_keys = {}
    for pid in PACK_VERSIONS:
        old = OUT_PACKS / f"{pid}.json"
        if old.exists():
            prev_keys[pid] = {e["key"] for e in json.loads(old.read_text(encoding="utf-8")).get("lexicon", [])}
    lost = sorted({k for ks in prev_keys.values() for k in ks if k not in lex})
    if lost:
        print("ERROR previously shipped keywords missing from the lexicon:", "; ".join(lost))
        return 1
    manifest = {"format": "ielts-lesson-manifest", "packs": []}
    for pid in PACK_VERSIONS:
        ls = by_pack.get(pid, [])
        keys = sorted({k for L in ls for k in L["kw"]} | prev_keys.get(pid, set()))
        lex_out = []
        for k in keys:
            e = {kk: vv for kk, vv in lex[k].items() if not kk.startswith("_") and kk != "forms" and vv not in (None, "", [])}
            lex_out.append(e)
        src_ids = sorted({s for L in ls for s in L["src"]})
        per_ids = sorted({p for L in ls for p in L["period"]})
        tp_ids = sorted({L["topic"] for L in ls})
        pack = {
            "format": PACK_FORMAT,
            "schema": PACK_SCHEMA,
            "id": pid,
            "version": PACK_VERSIONS[pid],
            "title_vi": PACK_TITLES[pid][0],
            "title_en": PACK_TITLES[pid][1],
            "published": PACK_PUBLISHED,
            "topics": [topics[t] for t in tp_ids],
            "sources": [sources[s] for s in src_ids],
            "periods": [periods[p] for p in per_ids],
            "lexicon": lex_out,
            "lessons": [lesson_out(L) for L in ls],
        }
        area_retired = [
            {k: r[k] for k in ("id", "kind", "q", "vi", "title", "retired_in") if r.get(k)}
            for r in retired
            if pid != "forecast-2026-q4" and (pid == "speaking-core") == r["kind"].startswith("P")
        ]
        if area_retired:
            pack["retired"] = area_retired
        content_hash = hashlib.sha256(json.dumps({k: v for k, v in pack.items() if k != "version"}, ensure_ascii=False, sort_keys=True).encode()).hexdigest()
        p0 = prev.get(pid, {})
        version = max(PACK_VERSIONS[pid], p0.get("version", 0))
        if p0 and p0.get("content_hash") != content_hash:
            version = p0.get("version", 0) + 1
        pack["version"] = version
        body = json.dumps(pack, ensure_ascii=False, separators=(",", ":"))
        pack["checksum"] = hashlib.sha256(body.encode()).hexdigest()
        path = OUT_PACKS / f"{pid}.json"
        path.write_text(json.dumps(pack, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
        manifest["packs"].append({"id": pid, "version": version, "file": f"assets/content/packs/{pid}.json", "lessons": len(ls), "content_hash": content_hash})
        print(f"wrote {path.relative_to(ROOT)}: {len(ls)} lessons, {len(lex_out)} keywords, {path.stat().st_size:,} bytes")
    (ROOT / "assets" / "content" / "manifest.json").write_text(json.dumps(manifest, indent=1), encoding="utf-8")
    return 1 if fatal else 0


def write_markdown_report(r, targets, sources, periods, forecast):
    lines = [
        "# Speaking & Writing content report",
        "",
        f"_Generated by `tools/content/build_content.py` on {r['generated']}. Counts below are produced by the validator, not estimated._",
        "",
        "## Complete lessons vs targets",
        "",
        "| Kind | Complete | Parsed | Target |",
        "|---|---:|---:|---:|",
    ]
    names = {"P1": "Speaking Part 1", "P2": "Speaking Part 2 (cue cards)", "P3": "Speaking Part 3", "T1": "Academic Writing Task 1", "T2": "Writing Task 2"}
    for k, t in targets.items():
        lines.append(f"| {names[k]} | {r['lessons_complete'].get(k, 0)} | {r['lessons_parsed'].get(k, 0)} | {t} |")
    lines += [
        "",
        f"* Forecast / recent-topic lessons (complete): **{r['forecast_complete']}** {r['forecast_by_kind']}",
        f"* Bilingual (EN–VI) answer sentences: **{r['bilingual_sentences']}** — every shipped sentence has a Vietnamese translation (validator rule).",
        f"* Keyword lexicon: **{r['lexicon_entries']}** entries; **{r['keywords_used_distinct']}** used in shipped lessons; "
        f"{r['lexicon_linked_to_vocab_db']} linked to an existing vocabulary-database entry; {r['keyword_occurrences']} keyword links in lessons.",
        f"* Topics with complete content: **{r['topics_with_content']}**",
        f"* Task 1 visual types: {r['t1_types']}",
        f"* Task 2 essay types: {r['t2_types']}",
        "",
        "## Validation rules (a lesson counts as complete only if all pass)",
        "",
        "* Every model-answer sentence has a Vietnamese translation; Task 1/Task 2 sentences also need commentary.",
        "* Every highlighted keyword `[[...]]` resolves to a lexicon entry with Vietnamese meaning, English explanation and a bilingual example.",
        "* Part 1: 30–120 words, ≥2 brainstorm ideas, ≥2 answer directions, outline, ≥2 keywords, grammar, alternatives, mistakes, practice.",
        "* Part 2: bilingual cue card (≥3 bullets), story suggestion, one-minute plan, notes, ≥4-step flow, ≥220-word answer, ≥6 keywords, alternative stories.",
        "* Part 3: question type, ideas, perspectives, framework, counter-argument, 80–230-word answer, ≥4 keywords.",
        "* Task 1: chart data validated (series lengths, pie totals = 100, table shape, map coordinates); every number in the model answer must appear in the chart data or in an explicit `derived:` list; ≥150 words; overview sentence.",
        "* Task 1 also needs paragraph-level analysis for every paragraph.",
        "* Task 2: thesis, ≥4-step outline, ≥2 body-paragraph developments, ≥4 paragraphs, ≥250 words, thesis + ≥2 topic sentences tagged, paragraph analysis, ≥3 paraphrasing techniques.",
        "* No duplicate ids or duplicate questions (normalised text fingerprint). Forecast lessons need source, period, source topic title and a reliability note.",
        "",
        "## Not automatically verifiable",
        "",
        "Naturalness of English, faithfulness of Vietnamese translations and pedagogical quality cannot be proven by these checks. "
        "All content was written for this app by the AI developer (Claude) and self-reviewed while writing; **no human linguist has reviewed it yet**.",
        "",
        "## Forecast periods",
        "",
    ]
    for p in periods.values():
        lines.append(f"* `{p['code']}` – {p['en']} ({p['start']} → {p['end']}): {p['status']}")
    lines += ["", "## Incomplete lessons (not shipped)", ""]
    if not r["lessons_incomplete"]:
        lines.append("None.")
    for lid, ps in r["lessons_incomplete"].items():
        lines.append(f"* `{lid}`: {'; '.join(ps[:5])}")
    lines += ["", "## Topic distribution (complete lessons)", "", "| Topic | P1 | P2 | P3 | T1 | T2 |", "|---|---:|---:|---:|---:|---:|"]
    for t, c in r["topic_distribution"].items():
        lines.append(f"| {t} | {c.get('P1', 0)} | {c.get('P2', 0)} | {c.get('P3', 0)} | {c.get('T1', 0)} | {c.get('T2', 0)} |")
    (ROOT / "docs").mkdir(exist_ok=True)
    (ROOT / "docs" / "SPEAKING_WRITING_CONTENT_REPORT.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    sys.exit(main())
