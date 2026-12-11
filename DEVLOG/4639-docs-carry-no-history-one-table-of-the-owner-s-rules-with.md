## Entry 4639 — 2026-12-10 15:07 PST — Docs carry no history; one table of the owner's rules with its drift check

CLAUDE.md rule 6 says every doc except the DEVLOG describes the current compiler. The docs did not: a count of the history marks
the code-comment scanner finds (dates, wave and run ids, review round ids, the past tense of the code, ids of defect and analysis
notes) read 13,962 marks in 647 files across `docs/`, `PROMPT.md`, `CLAUDE.md`, `.claude/skills` and `.claude/agents`. This change
(kb/Work PB6973, the tooling review's change 7, the part the code sweep left) takes it to 261 marks in 203 files, and the module
docstrings of `scripts/` that told a story from 59 marks to 0.

**The scanner reads prose.** `scripts/comment_history.py` has one scanner for code comments and for Markdown: every line of a
`.md` file under the prose roots is scanned, `docs/rearchitecture/evidence/` (recorded runs) and files that name themselves
generated are not, and `DEVLOG/` and `kb/Work/` are outside every root. `added`, the landing ratchet and the gate audit, now judges
a doc line a change adds or changes the same way it judges a comment line. `strip` runs `doc_pointers` on a `.md` line: a pointer to a
note that is not a decision or adjudication (a whole parenthesis, the tail of one, the head of one) goes, an owner decision loses its
date and keeps its attribution, a dated parenthesis goes, and a cell that began with a pointer loses the pointer's space. The
self-test has cases 160 and 170 for it (`PASS`).

**The sweep.** The mechanical pass took 13,962 to 6,827; seven parallel readers then rewrote the rest by file group. What a reader
changed in meaning, not only in marks, is listed here so a reviewer can find it:

- `docs/REARCHITECTURE_PLAN.md` fell from 5,394 to 1,817 lines. Section 0 is now the state that is true now (the measure, the worklist
  pointer, the landing gate, tool versions); the session-by-session log, the per-battery ledgers of the gates section and all of Part III
  (records of completed phases) are deleted, since git and the DEVLOG hold them. Section numbers 3, 4, 6 to 12 are kept because other
  documents cite them.
- `DESIGN-architecture-review.md` section 8.7 and `DESIGN-orchestrator-loop.md` sections 16.10 and 4.10.1 were history and are condensed or
  deleted; `DESIGN-external-repository.md` sections 12, 20 and 21 are present-tense summaries; `DESIGN-locale-facility.md` has one
  corrected fact (SYMBOLIC CHARACTERS, CLASS and CODE-SET use the same resolver); `pb59-mechanism-map-2026-08-09.md` is a stub and
  `CONFORMANCE-FIX-QUEUE.md` a pointer to the register.
- `docs/conformance/**` cells lost their dates and note ids. `docs/conformance/8/DRV-*.md` keep their `claude: <date>` signature cell:
  it is a key of the inventory schema's `signatures` map, so it is data, and its 100 marks stay counted.
- The module docstring of `scripts/orchestrator/plan_wave.py` is rewritten from 184 lines of stories to the planner's current rules,
  stated once; seven other module docstrings lose their story sentences.

**One table of the owner's rules.** `docs/OWNER_RULES.md`: 17 rules with one enforcing function (`file#symbol`) and one property test
each, and 6 rules only a reviewer can judge. `scripts/owner_rules.py --check` (the gate audit OWNER RULES, a CI audits step in the citations leg) fails
when a rule has no enforcer or two, a file or symbol is gone, a source does not resolve, a duplicate enforcer has no defect note, or the
table is below its floor; its cases under `scripts/selftests/owner_rules/` plant each (`PASS`). Two rules have a second enforcer today, each a
defect note: PB6996 (a conformance test's location: `generate.py` and the `golden_registered.py` hook) and PB6997 (a note id in a
comment: `id_ratchet.py` and `comment_history.py`).

**Side effects handled.** `scripts/spec/data/cite-resolve-baseline.json` is rewritten (1,713 to 1,712 entries, the plan's deleted block
gone); four citation designators in `docs/` are written in the canonical form (`GR4 a)` to `GR4a`); `id_ratchet.json` lowers from 269 to
262; `tests/version-matrix/conformance-register.json` is regenerated; `docs/DOC_INDEX.md` gains the table's row.

**What the self-review looked for.** Rewrites that invert a meaning (a past-tense failure turned into a present-tense rule that the code
does not hold), stranded punctuation and empty parentheses left by pointer removal (found and fixed: ` ()`, a cell that opened with a
space, a `:**` at a line start), references to a deleted section or heading (grepped in `scripts/`, `tests/`, `src/` and `.claude/`), and
reworded quotations of the standard (a 7-word run of the standards' text present before and missing after is listed by a shingle check).

