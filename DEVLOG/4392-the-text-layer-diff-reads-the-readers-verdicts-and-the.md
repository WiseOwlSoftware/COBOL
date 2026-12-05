## Entry 4392 — 2026-12-04 23:13 PST — The text-layer diff reads the readers' verdicts and the Markdown as it renders

`text_layer_diff.py` now reads each edition's `TEXT-LAYER-RESIDUAL-VERDICTS.json`. A verdict is keyed to the row's content
(its page and a digest of its words), and a verdict that no longer matches its rows stops the measure. A matched row
becomes READ-EXPLAINED. The Markdown is read as it renders: inline tags, unpaired asterisks, figures as HTML blocks,
and HTML comments as no text. 2002's touching punctuation spans are joined, and a line-end join keeps the printed
hyphen. LIGATURE, LEADER and LINE-END-HYPHEN explain the mechanical spellings, each its own class. `--require-zero`
counts everything left for a reader. Left now: 2002 has 57 rows on 43 pages, 17 of them missing spaces in its Markdown;
1985 has 1,590 punctuation/case rows and 93 Amendment entries not located. PB6051 and PB6135 stay open (kb/Work PB6764,
PB6135).

