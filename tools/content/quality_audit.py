"""Content quality audit for the Speaking & Writing lessons (used by build_content.py).

Produces blocking problems (a lesson is not shipped) and non-blocking warnings (listed for human review), and writes
  docs/CONTENT_QUALITY_AUDIT.md, docs/LESSON_COVERAGE_MATRIX.md, docs/CONTENT_GENERATION_PROGRESS.md.

Automated checks cannot judge naturalness, translation faithfulness or teaching quality; the reports say so.
"""
from __future__ import annotations

import re
from collections import Counter, defaultdict

STOP = set(
    "a an the of to in on at for and or but is are was were be been do does did you your yours i me my we our they their "
    "it its this that these those what which who whom how why when where whether there here with about as by from into "
    "than then so if would will can could should may might must have has had any some more most very".split()
)

# Task 2 question wording that each essay type must show (blocking when absent).
T2_TYPE_CUES = {
    "opinion": r"agree|disagree|your (own )?opinion|to what extent|do you think|is it (a )?(good|right|fair)|should",
    "discuss": r"discuss both|both (these |of these )?(views|sides)",
    "advdis": r"advantages?.*disadvantages?|benefits?.*drawbacks?|outweigh",
    "problem": r"problems?|issues?|difficult|solutions?|measures?|what can be done|how can",
    "cause": r"causes?|reasons?|why\b|what (has )?led|factors?",
    "twopart": r"\?.*\?",
    "posneg": r"positive or (a )?negative|positive or negative",
    "mixed": r".",
}
STAT_RE = re.compile(
    r"\b(\d+(?:\.\d+)?\s?(%|per ?cent))|(according to (a |the |one )?(recent )?(study|survey|report|research))|"
    r"\b(studies|research|surveys|statistics|data) (show|shows|suggest|suggests|prove|proves|indicate|indicates)\b",
    re.I,
)
HEDGE_RE = re.compile(r"\b(imagine|suppose|hypothetical|for instance, if|say,|let's say|according to the video)\b", re.I)


def content_tokens(q: str) -> set:
    toks = re.findall(r"[a-z']+", q.lower())
    return {t for t in toks if t not in STOP and len(t) > 2}


def jaccard(a: set, b: set) -> float:
    return len(a & b) / len(a | b) if a and b else 0.0


def digits_of(s: str) -> list:
    s = re.sub(r"\[\[([^\]|]+?)(?:\|[^\]]+)?\]\]", r"\1", s)
    return sorted(re.sub(r"[.,]", "", m) for m in re.findall(r"\d[\d.,]*\d|\d", s))


def audit(lessons, lex, strip_marks, words):
    """Returns (blocking: {id: [msgs]}, warnings: [(id, kind, msg)], stats)."""
    blocking = defaultdict(list)
    warnings = []
    stats = Counter()
    stats["lexicon_entries"] = len(lex)
    stats["lexicon_with_collocations"] = sum(1 for e in lex.values() if e.get("col"))
    stats["lexicon_with_synonyms"] = sum(1 for e in lex.values() if e.get("syn"))
    stats["lexicon_with_usage_note"] = sum(1 for e in lex.values() if e.get("use") or e.get("pat"))

    # 1. near-duplicate questions within a kind
    by_kind = defaultdict(list)
    for L in lessons:
        q = L.get("q", "")
        if L["kind"] == "T1":  # ignore the standard IELTS instruction shared by every Task 1 prompt
            q = re.split(r"Summari[sz]e the information", q)[0]
        by_kind[L["kind"]].append((L["id"], content_tokens(q), L.get("topic")))
    for kind, items in by_kind.items():
        for i in range(len(items)):
            for j in range(i + 1, len(items)):
                a, b = items[i], items[j]
                s = jaccard(a[1], b[1])
                if s >= 0.85 and len(a[1]) >= 3:
                    blocking[b[0]].append(f"near-duplicate question of {a[0]} (similarity {s:.2f})")
                    stats["near_dup_blocking"] += 1
                elif s >= 0.6 and len(a[1]) >= 4:
                    warnings.append((b[0], kind, f"similar question to {a[0]} (similarity {s:.2f}) – check they ask different things"))
                    stats["near_dup_warn"] += 1

    sent_owner = defaultdict(set)
    openers = Counter()
    for L in lessons:
        k, lid = L["kind"], L["id"]
        sents = [s for p in L["paras"] for s in p]
        # 2. essay type must match the question wording
        if k == "T2" and L.get("qtype") in T2_TYPE_CUES:
            if not re.search(T2_TYPE_CUES[L["qtype"]], L.get("q", ""), re.I | re.S):
                blocking[lid].append(f"T2 type '{L['qtype']}' does not match the question wording")
                stats["type_mismatch"] += 1
        # 3. numbers must survive translation
        for s in sents:
            en_d, vi_d = digits_of(s["en"]), digits_of(s["vi"])
            missing = [d for d in en_d if d not in vi_d]
            if missing:
                if k in ("T1", "T2"):
                    blocking[lid].append(f"number(s) {', '.join(missing)} missing from Vietnamese: '{strip_marks(s['en'])[:50]}'")
                    stats["number_mismatch_blocking"] += 1
                else:
                    warnings.append((lid, k, f"number(s) {', '.join(missing)} written differently in Vietnamese: '{strip_marks(s['en'])[:50]}'"))
                    stats["number_mismatch_warn"] += 1
            # 4. translation length sanity (catches truncated / missing parts)
            ew = words(s["en"])
            vw = len(s["vi"].split())
            if ew >= 6 and (vw < 0.6 * ew or vw > 3.2 * ew):
                warnings.append((lid, k, f"Vietnamese length {vw} words vs English {ew} – check translation is complete: '{strip_marks(s['en'])[:50]}'"))
                stats["vi_length_warn"] += 1
            # 5. unsupported factual claims in speaking / essays (Task 1 numbers are checked against chart data)
            if k != "T1" and STAT_RE.search(strip_marks(s["en"])) and not HEDGE_RE.search(s["en"]):
                warnings.append((lid, k, f"statistic / research claim – make sure it is presented as general or hypothetical: '{strip_marks(s['en'])[:60]}'"))
                stats["claim_warn"] += 1
            norm = re.sub(r"\W+", " ", strip_marks(s["en"]).lower()).strip()
            if len(norm.split()) >= 7:
                sent_owner[norm].add(lid)
        if sents:
            first = re.sub(r"\W+", " ", strip_marks(sents[0]["en"]).lower()).split()[:4]
            openers[(k, " ".join(first))] += 1

    # 7. identical sentences reused across lessons (template filler)
    for norm, owners in sent_owner.items():
        if len(owners) > 1:
            ids = sorted(owners)
            warnings.append((ids[-1], "-", f"sentence reused in {len(ids)} lessons ({', '.join(ids[:4])}): '{norm[:60]}'"))
            stats["reused_sentence"] += 1
    # 8. answer openers repeated many times (template feel)
    for (k, op), n in openers.items():
        limit = {"P1": 12, "P2": 6, "P3": 8, "T1": 8, "T2": 8}.get(k, 8)
        if n > limit and len(op.split()) == 4:
            warnings.append(("-", k, f"{n} {k} answers start with '{op} …' – vary openings"))
            stats["repeated_opener"] += 1
    return dict(blocking), warnings, stats


def write_docs(root, report, complete, lessons, warnings, stats, targets, problems, topics):
    names = {"P1": "Speaking Part 1", "P2": "Speaking Part 2", "P3": "Speaking Part 3", "T1": "Writing Task 1", "T2": "Writing Task 2"}
    gen = report["generated"]
    docs = root / "docs"
    docs.mkdir(exist_ok=True)

    # ---------------------------------------------------------------- quality audit
    sents = [s for L in complete for p in L["paras"] for s in p]
    lines = [
        "# Content quality audit – Speaking & Writing lessons",
        "",
        f"_Generated by `tools/content/build_content.py` (module `quality_audit.py`) on {gen}. All numbers are computed, not estimated._",
        "",
        "## Summary",
        "",
        "| Kind | Complete (shipped) | Parsed | Target | Gap |",
        "|---|---:|---:|---:|---:|",
    ]
    for k, t in targets.items():
        c = report["lessons_complete"].get(k, 0)
        lines.append(f"| {names[k]} | {c} | {report['lessons_parsed'].get(k, 0)} | {t} | {max(0, t - c)} |")
    tot = sum(report["lessons_complete"].values())
    lines += [
        f"| **Total** | **{tot}** | {sum(report['lessons_parsed'].values())} | {sum(targets.values())} | {max(0, sum(targets.values()) - tot)} |",
        "",
        f"* Model-answer sentences in shipped lessons: **{len(sents)}**, with a Vietnamese translation: **{sum(1 for s in sents if s.get('vi'))}** "
        f"({100 * sum(1 for s in sents if s.get('vi')) / max(1, len(sents)):.1f} %).",
        f"* Writing sentences with sentence-level commentary: **{sum(1 for L in complete if L['kind'][0] == 'T' for p in L['paras'] for s in p if s.get('note'))}** "
        f"of {sum(1 for L in complete if L['kind'][0] == 'T' for p in L['paras'] for s in p)}.",
        f"* Distinct interactive keywords in shipped lessons: **{report['keywords_used_distinct']}** ({report['keyword_occurrences']} keyword links); "
        f"lexicon entries linked to the vocabulary database: {report['lexicon_linked_to_vocab_db']}.",
        f"* Lessons blocked by validation (not shipped): **{len(problems)}**.",
        "",
        "## Automated checks",
        "",
        "Blocking (a lesson that fails is not shipped):",
        "",
        "* required fields per kind (analysis, ideas, outline, answer, translation, grammar, mistakes, practice …), answer length ranges;",
        "* every answer sentence has a Vietnamese translation; Writing sentences have commentary; Task 2 and Task 1 have paragraph analysis;",
        "* every `[[keyword]]` resolves to a lexicon entry with Vietnamese meaning, English explanation and a bilingual example;",
        "* unique ids; exact-duplicate questions (normalised fingerprint); **near-duplicate questions** (content-word Jaccard ≥ 0.85 within a kind);",
        "* Task 2 essay type must match the question wording (e.g. *discuss* needs “discuss both views”);",
        "* Task 1: chart data shape (series lengths, pie totals, table width, map coordinates, ≥ 4 process stages) and **every number in the model answer exists in the chart data or a declared derived value**;",
        "* Writing: every number in an English sentence also appears in its Vietnamese translation;",
        "* forecast lessons carry source, period, source title and a reliability note; sources have class, URL, publication and verification dates.",
        "",
        "Warnings (listed below for human review, not blocking): similar questions (Jaccard 0.6–0.85), Speaking numbers written differently in "
        "Vietnamese, Vietnamese/English length ratio outside 0.6–3.2, statistic or research claims in Speaking/Task 2, sentences reused in several "
        "lessons, many answers starting with the same four words.",
        "",
        "Checked elsewhere: pack checksums and Dart/Python fingerprint parity (`flutter test`), lessons.db import, foreign keys and dedupe "
        "(`test/db/lessons_test.dart`).",
        "",
        "## Warning counts",
        "",
    ]
    for k in ("near_dup_warn", "number_mismatch_warn", "vi_length_warn", "claim_warn", "reused_sentence", "repeated_opener"):
        lines.append(f"* {k}: {stats.get(k, 0)}")
    lines += [
        "",
        "## Keyword lexicon enrichment",
        "",
        f"* entries: {stats.get('lexicon_entries', 0)}; with collocations: {stats.get('lexicon_with_collocations', 0)}; "
        f"with synonyms: {stats.get('lexicon_with_synonyms', 0)}; with usage note/pattern: {stats.get('lexicon_with_usage_note', 0)}.",
        "* Every entry has a Vietnamese meaning, an English explanation and a bilingual example (blocking rule).",
    ]
    lines += ["", "## Warnings (for review)", ""]
    if not warnings:
        lines.append("None.")
    for lid, k, msg in warnings[:400]:
        lines.append(f"* `{lid}` ({k}): {msg}")
    if len(warnings) > 400:
        lines.append(f"* … {len(warnings) - 400} more (see release/content/content_report.json)")
    lines += ["", "## Blocked lessons", ""]
    lines += [f"* `{lid}`: {'; '.join(ps[:5])}" for lid, ps in problems.items()] or ["None."]
    lines += [
        "",
        "## Not verified automatically (needs a qualified IELTS teacher / bilingual editor)",
        "",
        "* naturalness and register of the English model answers; whether each answer really shows Band 7–8 features;",
        "* faithfulness and naturalness of every Vietnamese translation (only presence, numbers and length are checked);",
        "* accuracy of lexicon meanings and examples beyond their presence;",
        "* pedagogical usefulness of analyses, outlines and practice tasks.",
        "",
        "All content was written for this app by the AI developer (Claude) and self-checked while writing. **No human teacher or linguist has "
        "reviewed it.** Model answers are not officially graded.",
    ]
    (docs / "CONTENT_QUALITY_AUDIT.md").write_text("\n".join(lines) + "\n", encoding="utf-8")

    # ---------------------------------------------------------------- coverage matrix
    dist = defaultdict(Counter)
    for L in complete:
        dist[L["topic"]][L["kind"]] += 1
    lines = [
        "# Lesson coverage matrix",
        "",
        f"_Generated {gen} from complete (shipped) lessons. Topic counts show breadth only – they do not prove that a topic is taught well._",
        "",
        "Status: **broad** = Speaking and Writing, ≥ 6 lessons · **speaking** / **writing** = one skill only · **thin** = fewer than 3 lessons · **none** = no lessons.",
        "",
        "| Topic | Area | P1 | P2 | P3 | T1 | T2 | Total | Status |",
        "|---|---|---:|---:|---:|---:|---:|---:|---|",
    ]
    for code, t in topics.items():
        c = dist.get(code, Counter())
        total = sum(c.values())
        sp = c["P1"] + c["P2"] + c["P3"]
        wr = c["T1"] + c["T2"]
        status = "none" if total == 0 else "thin" if total < 3 else "broad" if sp and wr and total >= 6 else "speaking" if sp and not wr else "writing" if wr and not sp else "mixed"
        lines.append(f"| {t['en']} | {t['area']} | {c['P1']} | {c['P2']} | {c['P3']} | {c['T1']} | {c['T2']} | {total} | {status} |")
    lines += ["", "## Task 1 visual types", ""]
    for k, v in sorted(Counter(L.get("qtype") for L in complete if L["kind"] == "T1").items()):
        lines.append(f"* {k}: {v}")
    lines += ["", "## Task 2 essay types", ""]
    for k, v in sorted(Counter(L.get("qtype") for L in complete if L["kind"] == "T2").items()):
        lines.append(f"* {k}: {v}")
    lines += ["", "## Part 3 question types", ""]
    for k, v in sorted(Counter(L.get("qtype") for L in complete if L["kind"] == "P3").items()):
        lines.append(f"* {k}: {v}")
    (docs / "LESSON_COVERAGE_MATRIX.md").write_text("\n".join(lines) + "\n", encoding="utf-8")

    # ---------------------------------------------------------------- generation progress (restartable log)
    per_file = defaultdict(Counter)
    ok_ids = {L["id"] for L in complete}
    for L in lessons:
        f = f"content/{L['_dir']}/{L['_where'].split(':')[0]}"
        per_file[f][L["kind"]] += 1
        per_file[f]["ok"] += L["id"] in ok_ids
    lines = [
        "# Content generation progress",
        "",
        f"_Generated {gen}. Each `.lsn` file is one authored batch; this table is rebuilt from the files on every run, so it is always "
        "in sync with what is actually in the repository._",
        "",
        "| Kind | Complete | Target | Remaining |",
        "|---|---:|---:|---:|",
    ]
    for k, t in targets.items():
        c = report["lessons_complete"].get(k, 0)
        lines.append(f"| {names[k]} | {c} | {t} | {max(0, t - c)} |")
    lines += ["", "## Batches (files)", "", "| File | P1 | P2 | P3 | T1 | T2 | Complete |", "|---|---:|---:|---:|---:|---:|---:|"]
    for f in sorted(per_file):
        c = per_file[f]
        lines.append(f"| {f} | {c['P1']} | {c['P2']} | {c['P3']} | {c['T1']} | {c['T2']} | {c['ok']} |")
    lines += [
        "",
        "## How to resume",
        "",
        "1. Pick the kind with the largest gap and the thinnest topics in docs/LESSON_COVERAGE_MATRIX.md.",
        "2. Write a new batch file (`content/speaking|writing/<kind>_bNN.lsn`, format in content/FORMAT.md) – never edit ids of shipped lessons.",
        "3. `python tools/content/build_content.py --check --missing --quiet` → add missing keywords to a new `content/lexicon/*.lex` file.",
        "4. `python tools/content/build_content.py` (packs + reports; pack versions bump automatically), `flutter test test/db/lessons_test.dart test/unit`.",
        "5. Commit the batch.",
    ]
    (docs / "CONTENT_GENERATION_PROGRESS.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
