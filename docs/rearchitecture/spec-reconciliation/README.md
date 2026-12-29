# Spec reconciliation — durable findings ledger

Agent findings from the PDF-vs-markdown reconciliation land here, **one file per agent, written before the agent
returns**. That is the point of this directory: a rate limit, a session limit or a stopped workflow must not lose
work that has already been done. A finding that exists only in a workflow return value is gone the moment the run
is interrupted, and re-deriving it costs another full page render and read.

| file | written by | holds |
|---|---|---|
| `<dir>/compare-p<first>-p<last>.json` | a Compare agent (`agents/` for 2023, `2002/` for 2002) | `batch` (its pages), `pages_checked` (the pages it compared), `pages_unread` (each `{page, reason}`: a page it could not read), and `findings`, each with its `id` `p<page>-<n>` (n counting that page's findings from 1) |
| `<dir>/verify-<id>.json` (2023's older files: `verify-p<page>-<kind>-<n>.json`) | a Verify agent | `claim_id` (the id of the claim it judged), `claim_key` (that claim's content key, which the verifier copies from `merge_reconciliation.py --claim-key` on the compare file; the merge attaches the verdict only to the claim with that id and key), the claim **and** the adversarial verdict, standing alone |
| `LEDGER.json` / `REPORT.md` | `scripts/spec/merge_reconciliation.py --edition 2023 --write` | the 2023 merge: confirmed, refuted and unverified claims (the shape `spec-grammar-impact.js` reads), plus `pages_swept` and `pages_unread` |
| `2002/ranges.json` | `scripts/spec/reconcile_ranges.py --edition 2002` | the 2002 page-range plan: 882 pages in batches of 12, each marked `figure`, `ambiguous` and `clauses`, flagged and figure batches first, two halves of equal estimated work (`account1`, `account2`), each cut into runs of up to six batches (six of six, then one of one); generated and `--check`ed, never typed |
| `2014/ranges.json` | `scripts/spec/reconcile_ranges.py --edition 2014` | the 2014 page-range plan, by the same generator: 952 pages, 80 batches of 12, 31 flagged (the 55 ambiguous pages of the 2014 conversion run's `local.json`, §2014:11.2.1 and §2014:13.16.1), 54 with a figure; halves `account1` (38 batches) and `account2` (42) of equal estimated work; generated and `--check`ed, never typed |
| `LEDGER-2002.json` / `2002/REPORT.md` | `scripts/spec/merge_reconciliation.py --edition 2002 --write`, on the branch that closes a set of runs only | the 2002 merge, in `LEDGER-1985.json`'s shape (`edition`, `about`, `book_pages`, `pages_swept`, `pages_unread`, `claims`, `sweeps`, `boxes`): each claim with its `id`, its own verdict as `batch` (CONFIRMED, REFUTED, UNVERIFIED) and its decision; a re-merge keeps every decision (by claim id), sweep and box; held to the transcription by `verify_publishable.py --edition 2002` |
| `LEDGER-1985.json` | the 1985 reconciliation | `book_pages` (976), `pages_swept` (all 976) and `pages_unread` (none), and every claim of the 1985 batch passes with its decision (`APPLIED` with its edits, `REFUTED`, `ALREADY`, `FORMAT`, `BOX`, `FIGURE`, `KEPT`), the sweeps of each repair's siblings, and every level-2 box (`MARKED` with its blocks, `FORMAT`, `NOT MARKED`); kept apart from 2023's `LEDGER.json`, and held to the transcription by `verify_publishable.py --edition 1985` (TRANSCRIPTION-STATE.md "The 1985 transcription"); `LEDGER-2014.json` is held the same way since every claim in it was decided |
| `figures-<edition>/p<page>-<figure>.json` | a figure refuter (a scanned edition) | its verdict on the `figure`-th `<pre>` block (from 0) of PDF page `page` (the key), `drawn_lines` (the block's lines as drawn, copied from `sweep_figures.py --cross-check`'s ledger `drawn`: the identity, so a verdict whose ordinal a `<pre>` added or removed earlier on the page shifted onto another block is refused, never applied to it), `decided` (`generated`, `drawn`, `neither`, or `not-a-format`), `figure_lines` (the decided figure drawn by FIGURE-STYLE.md, for `drawn` the batch's drawing redrawn by `figure_reading.restyle`; none for `not-a-format`) and `reason` (what the printed page shows). `sweep_figures.py --edition <edition> --apply` writes it; `load_verdicts` refuses a malformed one, and the gate runs `sweep_figures.py --edition 1985 --identity`, which holds every verdict to the block it names |
| `TEXT-LAYER-DIFF-<edition>.json` (1985, 2002) | `scripts/spec/text_layer_diff.py --edition <edition> --arbitrate` | the word diff of each page's PDF text layer against its Markdown, every difference classed (the script's docstring defines each class), bound to its inputs by SHA-256; see "The PDF text-layer diff" below |
| `<edition>/TEXT-LAYER-RESIDUAL-VERDICTS.json` (1985, 2002) | the readers of the rows the diff leaves (kb/Work PB6135) | one record per row content a reader judged against the rendered page: `page`, `key` (`text_layer_diff.row_key`, a digest of the row's text-layer and Markdown words), `pdf`, `md`, `rows` (how many rows of that page carry that content), `verdict`, `evidence` and, for an AMENDMENT, `c_numbers`; an `MD-ERROR` record was repaired and must match no row |

A `compare-*.json` with `findings: []` is meaningful — it is evidence that the pages in its `pages_checked` were swept
and found clean. A page is swept ONLY when its agent lists it there; a page the agent could not read is in
`pages_unread` with the reason, and a batch with no file is unswept. Its **absence** is indistinguishable from work that
never ran, which is why agents write it either way.

## Reading progress, including mid-run

```
python scripts/spec/merge_reconciliation.py --edition 2002            # validate and report; writes nothing
```

Safe to run while agents are still working, and it writes nothing. It names the unread pages with their reasons and
the unswept pages against the transcription's page count, and separates claims into confirmed / refuted /
**unverified**. Unverified claims are not actionable — a claim without its own adversarial verdict is a hypothesis, and
acting on one risks "fixing" correct text. It trusts nothing it cannot check: an unreadable file, a compare file whose
pages do not account for its batch exactly, a finding without its id, a verdict naming no claim or a second verdict
for one claim makes the merge exit 1 naming the file, and nothing is written (the module docstring states every rule).
It merges only the edition's own directory (`agents/` for 2023, `2002/` for 2002); 1985 has no row, because its ledger
came from the Message Batches passes and a merge would overwrite its decisions.

## Running a 2002 range (kb/Work PB5255)

The decisions (the project owner's controller):
the 2002 reconciliation runs through this Workflow on the plan's quota, never Message Batches; its agents are Opus at
effort medium; all 882 pages are reconciled, the flagged batches (the 57 ambiguous pages, §2002:11.1.1 and
§2002:13.14.1) and the figure batches first; every claim is verified by its own adversarial agent; the refuter pass
over every drawn figure is the campaign's second phase.

1. **Make a branch and a worktree for the run.** The agents write into `outDir`, the 2002 directory of THAT
   worktree, and build their work units from that worktree's transcription; the branch lands the files.
2. **Pick the next run** from the plan, never a typed list:
   ```
   python scripts/spec/reconcile_ranges.py --edition 2002 --check
   python -c "import json; d=json.load(open('docs/rearchitecture/spec-reconciliation/2002/ranges.json', encoding='utf-8')); print([r['run'] + ' ' + r['pages'] for r in d['halves']['account1']['runs']])"
   ```
   Account 1 runs the `account1` half's runs in order, account 2 the `account2` half's; the halves are of equal
   estimated work and each starts with its flagged and figure batches.
3. **Call the Workflow** with every argument (each is required; a missing or unknown one stops the run before any
   agent starts). The first run of `account1`, from a worktree at `E:/COBOL/.claude/worktrees/<branch>`:
   ```
   Workflow({ scriptPath: ".claude/workflows/spec-reconcile.js", args: {
     pages: "1-12,37-48,85-96,157-168,193-204,253-264", edition: 2002, model: "opus", effort: "medium",
     outDir: "E:/COBOL/.claude/worktrees/<branch>/docs/rearchitecture/spec-reconciliation/2002",
     workDir: "E:/Temp/specrecon-2002-account1-r01" } })
   ```
   `workDir` is the run's own scratch directory (name it after the run), so two fleets on one machine never share
   their renders. A gap in `pages` starts a new batch, so each batch of the plan is one Compare agent and its file is
   `compare-p<first>-p<last>.json` after the plan's batch.
   THE FILE IS THE RECORD. An agent writes its file and its return separately and can
   retype one differently, so nothing the run counts or a verifier copies is an agent's retyping. Each compare agent
   writes its file, then runs `merge_reconciliation.py --compare-summary <its file>` (the file read by the merge's own
   rules) and returns that line. Each verify agent runs `merge_reconciliation.py --claim-key <compare file> <claim id>`
   and judges, and copies the key of, the claim that the FILE holds. The script computes no key and validates nothing
   itself. The run's result is `ok` only when every batch's summary shows a valid file, no page was unread and every
   claim has its own verdict. Otherwise `batches_without_valid_compare`, `pages_unread` and `unverified` name what is
   missing: an id the file does not hold makes the verifier's command fail by name, and the claim is listed with that
   reason. A workflow script cannot read files, so a summary an agent shortened would go unseen by the run. Step 4's
   merge reads the files themselves, names any claim with no verdict, and is the proof.
4. **Land the run's agent files, and only those.** In the run's worktree, `python scripts/spec/merge_reconciliation.py
   --edition 2002` must exit 0 (every file valid); then commit exactly the run's new files, `git add
   docs/rearchitecture/spec-reconciliation/2002/compare-*.json docs/rearchitecture/spec-reconciliation/2002/verify-*.json`,
   never `LEDGER-2002.json` or `2002/REPORT.md`, and land the branch as a pull request (`gh pr create`, `gh pr merge <n> --auto`). The
   file names are the batch and the claim id, the two accounts' halves share no batch, so two run branches never touch
   one file and land in either order.
5. **Close a set of runs: write the ledger once.** When the runs of a round have landed (both accounts' runs, or any set
   the operator chooses), ONE branch from current main runs `python scripts/spec/merge_reconciliation.py --edition 2002
   --write`, commits `LEDGER-2002.json` and `2002/REPORT.md`, proves them with `--check` (`=== MERGE CHECK: CURRENT`),
   and lands. Only that branch edits the ledger; a branch that records decisions in it (a repair) starts from main
   after it, and no two branches edit `LEDGER-2002.json` at once. Between closings, main's ledger lags its agent files
   and `--check` says `STALE` there; that is expected, and the reason `--check` is not a gate audit during the campaign.

## Re-running a batch

The page list is an argument, so pass just the batches to re-run (the other arguments as above), each from the plan:

```
Workflow({ scriptPath: ".claude/workflows/spec-reconcile.js", args: { pages: "<the batches to re-run>", edition: 2002, model: "opus", effort: "medium", outDir: "<worktree>/docs/rearchitecture/spec-reconciliation/2002", workDir: "<this run's scratch>" } })
```

The Workflow does not look at the disk, so it recomputes every batch it is given: give it only the batches with no
valid compare file, or with unread pages.

THE RE-RUN RULE: a re-run batch replaces its earlier files as a unit, and the run on disk
wins. Its compare file replaces the earlier one under the same name, and it numbers its claims afresh, so an id such as
`p5-1` can now mean another claim. FIRST delete that batch's `compare-p<first>-p<last>.json` and every
`verify-p<page>-<n>.json` of its pages on the re-run's branch. If one is left behind, the merge refuses it by name: each
verdict carries its claim's content key (`claim_key`: the page, kind, `pdf_says`, `markdown_says` and `why_it_matters`)
and attaches only to a claim with that key, so an earlier run's verdict attaches only if the new run holds exactly the
claim it judged. The merge refuses; it never deletes. The workflow cannot see the disk, and an agent told to delete
files could delete a valid verdict, whereas a refusal loses nothing. A decision already recorded on a claim is held to
the same key: if the claim now differs in any of those fields, or is gone, the next `--write` refuses it, so it is
decided again, never moved.

## The PDF text-layer diff (1985, 2002; kb/Work PB6135)

```
python scripts/spec/text_layer_diff.py --edition 2002 --arbitrate            # measure, second reading, verdicts; writes the JSON
python scripts/spec/text_layer_diff.py --edition 1985 --check                # the gate: the JSON is current (no PDF needed)
python scripts/spec/text_layer_diff.py --edition 1985 --check --require-zero # the closing condition: nothing left for a reader
```

The diff aligns each page's text-layer words with that page's Markdown words, read as the Markdown renders (an inline tag
no space, a figure an HTML block, an HTML comment no text). Every difference is classed: a rule explains it (OCR damage,
a ledger correction, an Amendment applied in place, a table header read in another order, a renumbered marker, and the
three mechanical spellings LIGATURE, LEADER and LINE-END-HYPHEN), or a second OCR reading arbitrates it, or a reader's
verdict explains it (READ-EXPLAINED), or it is LEFT FOR A READER: PUNCT, CASE, UNCOVERED, LIKELY-ERROR, UNEXPLAINED,
INDENT, and each Amendment entry a note names that was not located. A rule excuses only what it proves.
TABLE-HEADER needs the header's cells (a `<th>` or pipe header row; a `<td>` row is a body row) laid out as printed: each
cell's words in reading order, every cell left of or above another as the layer words' boxes place them.
FOOTNOTE-RENUMBERED needs the marker's whole series, followed across pages, renumbered by an offset that only grows.
INDENT measures a table's `&nbsp;` hierarchy: each body row's first word is placed at its layer word's left edge, and
the table's column grid is fitted from its own rows. A row more than half a column off is INDENT. A row the layer cannot
place is INDENT-UNMEASURED, which is counted but never treated as agreeing (kb/Work PB6809). `--require-zero` fails on anything left. An Amendment applied in
place is checked against the text of the ONE change its `> ⚠ **CORRECTED` note names. That text is read from the
Markdown's own transcription of the Amendment change lists (1985: PDF pages 831-856 and 913-960, `Run.amendments`),
which the diff checks against their print like any other page. A note locates its change by its page, its page cell
and its quoted instruction.

A reader judges a left row from the page rendered by `render-spec-page.py` and records the verdict in
`<edition>/TEXT-LAYER-RESIDUAL-VERDICTS.json` by the row's content key, never by its index or line. A verdict that no
longer matches the number of rows it judged (the row changed, went away or multiplied) stops `--arbitrate`, which writes
nothing until the verdict is re-keyed or read again: a stale verdict is never dropped in silence. A Markdown error a reader
finds (MD-ERROR) is repaired in the Markdown in the same change and stays in the file as a record that must match no row.

---

## 2014 STATUS: reconciled and repaired

All 952 pages were compared (kb/Work PB5255's Workflow, fourteen runs) and merged into `LEDGER-2014.json`: 134 claims, 74
confirmed (13 normative, 57 structural, 4 cosmetic), 60 refuted. Every confirmed claim is decided `APPLIED` with its edits,
and the repairs of the siblings no claim named are its `sweeps`. `LEDGER-2014.json` is in
`verify_publishable.LEDGER`, so `verify_publishable.py --edition 2014` holds the transcription to it: every page compared,
every claim decided, every edit and sweep on its page. Two of the repairs were the figure generator's (`figure_extract.py`,
`render_figure.py`), so `sweep_figures.py --check --edition 2014` regenerates them; a re-run batch's decisions are kept by
claim id and key, as for 2002.

## 2002 STATUS: every page reconciled, every claim decided

All 882 pages are compared (the fourteen runs, merge 13ae4e1271 to merge 9458324963): 123 claims, 83 confirmed (17 normative, 62
structural, 4 cosmetic), 40 refuted, each with its own adversarial verdict. Every confirmed claim is APPLIED with its
edits, made from the rendered page, and each repair's siblings are recorded as the ledger's
`sweeps`. `LEDGER-2002.json` is in `verify_publishable.LEDGER`, so `verify_publishable.py --edition 2002` holds the
transcription to it (every claim decided, every repair and sweep on its page). The refuter pass over every drawn
figure (the campaign's second phase) has not run.

## 2023 STATUS: sweep COMPLETE — repairs pending

All 1,261 pages reconciled, every claim adjudicated: **346 claims · 210 confirmed · 136 refuted · 0 unverified**
(41 normative · 123 structural · 46 cosmetic).

**The repair order is `REPAIR-PLAN.md` in this directory. All 210 are in scope — cosmetic included.**

## What the 2023 reconciliation established

Coverage is COMPLETE — all 1,261 pages were compared against the canonical PDF and every claim adjudicated.
`LEDGER.json` is the SSOT for the findings; `REPAIR-PLAN.md` is the order and the mechanism.

⛔ The **FIGURE** classes are now closed by CONSTRUCTION rather than by repair: every general format is
generated from the printed page by `scripts/spec/render_figure.py` and written by `sweep_figures.py`, whose
`--check` regenerates and compares; it needs the PDF and no gate runs it. The standing gate audit of the scanned edition is
`sweep_figures.py --edition 1985 --identity` (FIGURES 1985 in `scripts/docchecks/gates.py`). Do not hand-repair a figure, regenerate it.

