## Entry 4399 — 2026-12-05 02:00 PST — Every punctuation and case row is read; 2002's text-layer diff reaches zero; 1985 leaves only 93 Amendment entries

The text-layer diff (`scripts/spec/text_layer_diff.py`) left 57 rows on 2002 and 1,590 on 1985 that no rule explained.
Most were PUNCT and CASE. Workflow wf_d34bf03b-6a9 at 5fef99efc3 read every one against the rendered page, with Opus readers
and one refuter.

- **1985:** LAYER-ERROR 1,033, STRUCTURE 470 (brackets and braces in general formats, set apart from their words) and
  AMENDMENT 87. There was no Markdown error.
- **2002:** TOOL 26, STRUCTURE 14, MD-ERROR 13 (all upheld by the refuter) and LAYER-ERROR 4.

**2002 repairs.** 15 lines of `specs/ISO_COBOL_2002.md` changed, each by a space or a hyphen only:
- the converter's missing spaces (`theTYPEDEF`, `item.The` and their siblings);
- two soft hyphens it kept (`char-acter`, `nu-meric`);
- `imperative- statement-2`, and its sibling `interface- name.` (p184), which a sweep found and the text layer confirmed.

The 2002 catalog was regenerated. Nine rule texts changed digest, and the seven of them that were adjudicated were restated
CONFORMS against the new text, with GAP unchanged. One unit changed digest and is still pending.

**What the repairs did to the 2002 lineage.** Seven repaired rules now pair word for word with their 2023 rules, and the
lineage candidates and screen were regenerated. Two of them had been stored as own verdicts from pointers. A second read,
`lineage-reads-2002/v-01`, superseded their first reads and answered the screen's flags, and an Opus refuter upheld it.
The two rules are KEPT now. To allow that, the writer no longer counts a verdict emptied by a KEPT record as a statement
loss (`statement_losses`), since the verdict moves to the chain.

**TOOL rows, fixed in the tool.** A printed line-end hyphen that the Markdown keeps is now LINE-END-HYPHEN wherever a
soft hyphen cannot stand (`kept_hyphen`). That covers three cases:
- beside a digit, as in the code-point ranges `0250-02A8`;
- in a word spelled twice or more and more often than its joined form, as `file-name-1` is 248 times against the print's
  own `filename-1` twice;
- in a compound spelled once, whose joined form is never spelled and whose continuation is a word, such as
  `general-purpose` or `cross-reference`.

One TOOL row, `argument*` on p595, was misdiagnosed by its reader. The Markdown reads it correctly, and the row comes from
cells read in another order, so it is recorded as TABLE/FIGURE.

**Verdicts.** The verdict files are keyed by row content, and a verdict can now explain a PUNCT or CASE row.
- 2002: 137 records became 168.
- 1985: 872 records became 2,314.

**Result** (`--arbitrate`, no STALE verdict):

| edition | left for a reader | `--require-zero` | what remains |
|---|---|---|---|
| 2002 | 57 → 0 | exit 0 | nothing; PB6764 is landed |
| 1985 | 1,683 → 93 | exit 1 | Amendment entries the layer does not locate, on 30 Amendment pages; PB6051 and PB6135 stay open |

