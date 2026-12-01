# Lesson authoring format

Files: `content/speaking/*.lsn`, `content/writing/*.lsn`, `content/forecast/*.lsn`, lexicon `content/lexicon/*.lex`.
Build & validate: `python tools/content/build_content.py` (`--check` validate only, `--missing` list keywords
without a lexicon entry). Only lessons that pass every rule for their kind are shipped.

## Lesson
```
### <P1|P2|P3|T1|T2> <id>
topic: <code from content/topics.txt>
title: / title_vi:        (P2, T1, T2)
q: English question / prompt
vi: Vietnamese translation
qtype: (P3: opinion compare cause solution predict evaluate explain hypothetical;
        T1: line bar pie table mixed process map multi;
        T2: opinion discuss advdis problem cause twopart posneg mixed)
src: orig | <source ids>      period: <period codes>      fc_title: / fc_note:   (forecast lessons)
ask: what the examiner wants (VI)
idea: brainstorm point (repeatable)
dir: label | answer direction (repeatable)
persp: perspective (P3)      frame: framework (P3)      counter: counter-argument (P3)
bullet: EN || VI (P2 cue-card bullets)   follow: EN || VI   story:   prep:   notes: (repeatable)   altstory:
feat: / compare: / overview: / omit:     (T1)      derived: <number> = <explanation>  (T1 numbers not in data)
thesis:   para: label | topic sentence | main idea | explanation | example | link to thesis   parans:  (T2)
plan: label | detail (repeatable)
chart:            (T1, JSON on the following lines)
ans:              (one sentence per line: EN || VI [|| commentary]; blank line = new paragraph;
                   prefix {thesis} {topic} {overview} {conclusion} {intro} to tag a sentence role;
                   mark keywords as [[surface]] or [[surface|lexicon key]])
why:   gram: pattern | explanation | example   alt: original => alternatives   mis:   prac:
```

## Lexicon entry
```
@ phrase
type: word|phrase|collocation|idiom|phrasal|linking|structure|expression
vi: meaning      en: explanation      ex: EN example || VI translation
use: usage      col: a; b      syn: a; b      pat: pattern      mis: common mistake
forms: inflected; variant; forms   (aliases that may appear in [[...]] markers)
```
