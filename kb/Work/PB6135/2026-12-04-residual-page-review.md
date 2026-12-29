# PB6135 - the 1,036 residual rows are reviewed against the printed page: 3 Markdown errors, repaired (2026-12-04)

**What was read.** The rows `text_layer_diff.py --arbitrate` leaves for a reader at origin/main 22c2f06b79: LIKELY-ERROR
198, UNEXPLAINED 554 and UNCOVERED 284, 1,036 rows on 336 pages. Workflow wf_6f4fa5b9-da5 ran 8 Opus readers, one per
page slice of about 130 rows. Each judged every row from the page rendered by `render-spec-page.py --edition 1985`. One
Opus refuter then tried to overturn every MD-ERROR. The harness and the raw outputs are in
`E:/COBOL-coord/scratch/pr85-residual/`. The record of every row is
`docs/rearchitecture/spec-reconciliation/1985/TEXT-LAYER-RESIDUAL-VERDICTS.json`.

| verdict | rows | meaning |
|---|---|---|
| LAYER-ERROR | 374 | the print agrees with the Markdown; the text layer misread it (box rules read as `l`/`I`/`]`, specks, folios) |
| TABLE/FIGURE | 267 | a table or figure rendered by design; the printed content is the same |
| ORDER | 218 | the same words in another reading order (element-summary tables, two-column lists, contents folios) |
| AMENDMENT | 172 | an Amendment or Errata change applied in place, each under its CORRECTED note (the C-number is in the record) |
| MD-ERROR | 3 | the Markdown says what the print does not: all 3 UPHELD by the refuter, repaired in this change |
| SOURCE | 1 | p612: folios XIII-30 and XIII-31 come from the GovInfo public scan this PDF lacks (PB4952, PB5789) |
| STRUCTURE | 1 | p906: the transcription's `# AMENDMENT 2` part divider, the same convention as the Amendment 1 divider |

The two by-design rows were UNDECIDED by their readers, who rightly said that the rendered page cannot settle them. The
operator decided them (SOURCE, STRUCTURE) because both are conventions the transcription records elsewhere.

**The three repairs** (`specs/ANSI_COBOL_1985.md`):
1. p407 (VII-33): the running head `Sequential I-O - VALUE OF` was missing above `### 3.9 THE VALUE OF CLAUSE`; every
   neighbouring page carries its own.
2. p837 (A-7) and p853 (A-23): each table carried an invented header `| Entry | ...`. The print has no column header
   there, so the header row is empty now. A sweep for `^| Entry |` finds no other.

**Measured after the repairs** (`text_layer_diff.py --edition 1985 --arbitrate`, merged with main after merge 7f3b1fec0d): against
main, LIKELY-ERROR 195 -> 194 (p407), UNCOVERED 285 -> 283 (p837, p853), OCR-ARBITRATED 1758 -> 1759; nothing else moved.

**Findings for the tool, not the text:**
- Blank pages whose Markdown is only an HTML comment (p2, p84, p374, p470, p514, p552, p574, p658) and the scan's
  duplicate folios (p527-528) appear as rows because the diff counts the comment's words. The diff should skip `<!-- -->`.
- The verdicts are not yet read by `text_layer_diff.py`, so `--require-zero` still reports these rows as UNEXPLAINED.
  PB6051 closes once the tool reads this verdict file as an explanation, keyed to stable row content and not to line
  numbers, so that `--require-zero` is GREEN, and once the 93 Amendment entries that were not located are accounted for.
  That tooling is the next step on this note.
