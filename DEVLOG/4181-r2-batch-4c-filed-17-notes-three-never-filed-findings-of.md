## Entry 4181 — 2026-11-30 09:07 PST — R2 batch 4c filed (17 notes), three never-filed findings of batches 1f and 3b, the stale data-binding shards wait for a re-pin (PB6526), and PR #2200's hung Windows shard (PB4571)

**R2 batch 4c** reviewed runtime-values-2, runtime-io-2 and runtime-io-4 at pin 9e65164eb (Workflow wf_e5fb62ca-d88, 129
agents, `--mix new`). `r2_collect.py` printed `COMPLETE — pairs 15 · upheld 18 in 17 mechanism(s) · refuted 2 · leads 56 ·
invalid 4 · already tracked 14`. `file_census_notes.py --r2` filed its 17 mechanisms as PB6518-PB6525 and PB6527-PB6535.
Two of them are defects: PB6521 (CloseAll runs the termination COMMIT outside its collect-every-failure discipline)
and PB6527 (READ PREVIOUS after START LAST on a sequential file skips records). The batch's
measured cost record joins `model_rules.json` `cost.r2.batches`.

**The R2 filer dropped findings whose shard-local id an earlier pin had used** (branch review R1-1). `file_r2` keyed
filed findings by the bare finding id. Ids such as `runtime-io-2--code--f1#1` are numbered within their shard, so a
review at the next pin reuses them for other findings. The first filing of batch 4c skipped ten upheld findings as
"already-filed", because notes from pin cd85e4901 carried the same ids. One example: `runtime-io-2--code--f1#1` is a
CloseAll COMMIT defect at 9e65164eb and a matching-by-ASSIGN finding in PB2748. `scan_r2` now reads every id with its
pin: the title's pin for the note's own findings, and the `R2 at <pin>` of a `merge_into_note` line for one joined
later. `file_r2` matches a batch against the ids filed at its own pin. A note whose title names no pin (PB6139-PB6141)
is read as holding its ids at every pin, under its own skip reason, so nothing is filed twice or dropped silently.
The self-test covers both. The recovered findings: batch 4c's CloseAll defect (PB6521) and the other nine of its ten
colliding ids.

**Batches 1f and 3b had upheld findings that were never filed** (not an id collision: the round-1 filer files them too).
A dry run of the filer over every batch at this pin found them, now filed: PB6536 (1f: the raise-declaration registry
has no home in the EcBinder decomposition), PB6537 and PB6538 (3b: AlphabetDef and NationalAlphabetDef; the
relational-operator fold MapOperator and NegateOp, which drifted after PB2624 landed). One more joined PB6309
(procedure-binding-3--duplication--f2#2). The same dry run over all eighteen batches now writes nothing.

**The R2 filer names the design document of a bare `§N`.** The first gate of this branch went RED on CITATIONS: the
batch's notes carried bare `§8.2` and `§8.3`, which are sections of DESIGN-architecture-review, but the audit read them
as clauses of the standard. `render_r2` now passes text and title through `qualify_design_refs`. It qualifies a bare
number that heads a section of that document only when nothing, punctuation, Markdown emphasis or a plain word stands
left of it. A named document (`R69 §4`, `PROMPT.md §4`, `DESIGN-architecture-review §8.3`), a `§2023:` citation and a
longer number (`§8.3.1a`) are left as written. The branch review's R1-2 found the first version rewriting `R69 §4`, and
the self-test now carries each of these cases. `audit_code_citations.py --check` printed `⛔ 0 finding(s)`.

**PB6526 (decision):** data-binding shards 7-13 have changed almost entirely since the pin (all files but one of
data-binding-9's 37), through the SymbolTable decomposition, so R2 does not review them there. They wait for a re-pin,
and the low-churn runtime shards go first.

**PB4571 addendum:** PR #2200's merge group hung Windows shard 2/7 past the job's 30-minute limit, and no test results
were uploaded. On the merged tree the branch's finisher ran that shard's Conformance tests five times, CI-shaped
(4212/4212 in 1-2 minutes each, no hang). The queue's re-run passed (4m29s), and #2200 merged. This is the second hung
shard with no evidence.

