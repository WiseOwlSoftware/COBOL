## A citation baseline entry's source is the file that holds it: a hand-made `settle:` commit moves no toleration

Built on branch `pb7079-job-lease` (fast-forwarded to the integration's head `fde9719655`), from a read-only review of
that head, per DESIGN-landing-pipeline.md section 5.3.

**Finding 3 (high).** `settle.citation_entries` keyed an entry by `(citation, kind)` only, and
`audit_code_citations.read_baseline` built each entry as `{"file": source, **e}`, so an entry's own `file` key won.
Adding `"file": "docs/other.md"` to an entry of `x.md.json` changed no identity, so `settle.settled_commit` read the
commit as a shrink, review coverage excused it as mechanical (`prune_worktrees.mechanical`), and the audit then
tolerated a new failing citation in `other.md`.

- **Built.** `scripts/spec/audit_code_citations.py`: `BASELINE_KEYS` (`line`, `citation`, `kind`, `reason`) and
  `baseline_entries`, the one reader of a baseline file's entries, which refuses a document that is no list of
  objects and an entry carrying a key the format does not have; `read_baseline` reads through it and sets each entry's
  `file` from the baseline file's own name, last (`{**e, "file": source}`). `scripts/settle.py`: `citation_entries`
  reads identities through `baseline_entries`, so the settled-commit test and the audit read one format, and a planted
  key is a refusal, which `shrinks` reads as no shrink (the commit is not excused). `pin_growth.py` reads the same
  entries through `settle.citation_entries`: such a file is NotRun there.
- **Cases.** `audit_code_citations.py --self-test`: "the baseline reader refuses an entry carrying a key no entry has"
  (declared in `scripts/self_test_arms.py`): the entry with a `file` naming `docs/y.md`, planted in `docs/x.md`'s
  baseline file, is refused naming that file and the key. `test_settle.py` case_g: a `settle:` commit that removes
  one entry and gives another a `file` of its own is not a settled commit.
- **The sweep.** `settle.py`'s table holds two settlers. The citation baseline's is the per-file one, fixed here. The
  edges settler's file (`architecture-edges.json`) is one file whose entries carry their own identity in full (`from`
  and `to` included, `settle.edges_entries`), and its `census` key is no entry: the census drift test checks it. No
  other settler keys an entry's source by the file that holds it, so no other has the "entry overrides its file's
  identity" shape.
