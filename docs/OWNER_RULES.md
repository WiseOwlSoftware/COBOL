# The owner's rules: one table, one enforcing function each

Every standing rule the owner gave is a row here. A rule that a machine can judge names ONE enforcing function (`file#symbol`: a
`def`, a class, a method or a module-level name the file defines) and ONE property test that fails when the rule is broken.
A rule that only a reader can judge names the review role that judges it. `scripts/docchecks/rules.py` (the `OWNER RULES` checks
of `python scripts/doc_audits.py --check`, a gate audit) fails when

- an enforced row names no enforcer, more than one, or a file or symbol that does not exist;
- a property test names a file or symbol that does not exist;
- a source does not resolve (a `CLAUDE.md` rule number, a `MANDATORY-PRACTICES` row, a `PROMPT.md` section, a document path, a
  decision or adjudication note that exists in `kb/Work/`);
- a rule has a second enforcing function (the `Also enforced by` column) with no defect note (`kb/Work/PB<n>.md`, kind `defect`)
  filed for the duplication;
- a judgment row names a reviewer file that does not exist, or the table holds fewer rows than the floor (a table that lost its
  rows reads as a pass otherwise).

A new owner rule adds its row in the change that gives the rule its enforcer; a rule is not enforced until its row is green.
The count of enforcing functions per rule is the measure: 1 is the target, and a row with an `Also enforced by` entry is a
defect to close by removing one of the two.

## Rules a function enforces

| Id | Rule | Source | Enforcer | Property test | Also enforced by |
|---|---|---|---|---|---|
| OR01 | Every citation of the standard is in the edition form and the cited rule's text is the standard's. | CLAUDE.md rule 1 | `scripts/spec/cite.py#resolve` | `scripts/spec/cite.py#self_test` | |
| OR02 | A comment, docstring or doc paragraph carries no change history: no date, wave or run id, review round id, past-tense story or defect-note id. | CLAUDE.md rule 6; PB6973 | `scripts/comment_history.py#added` | `scripts/selftests/comment_history/test_comment_history.py#case_110_an_added_history_line_is_red` | |
| OR03 | Every landing on main carries exactly one numbered DEVLOG entry. | CLAUDE.md rule 6; PB3025 | `scripts/devlog.py#check` | `scripts/devlog.py#self_test` | |
| OR04 | `kb/Work/` is the one work register: each note is well formed, one item each, its status and `closes_rows` written in the change that does the work. | CLAUDE.md rule 8 | `scripts/spec/work.py#check` | `scripts/selftests/spec/work/test_work.py` | |
| OR05 | A tip with no GREEN gate record of its own never lands. | CLAUDE.md Testing and landing; PB3023 | `scripts/orchestrator/enqueue.py#tested_locally` | `scripts/orchestrator/enqueue.py#self_test` | |
| OR06 | A branch lands only after a read-only reviewer's CLEAN stamp on its head. | MANDATORY-PRACTICES I10; PB3027 | `scripts/orchestrator/enqueue.py#review_gate` | `scripts/orchestrator/enqueue.py#self_test` | |
| OR07 | No agent pushes directly to main. | CLAUDE.md Testing and landing | `scripts/hooks/forbidden_commands.py#_names_main` | `scripts/hooks/test_forbidden_commands.py` | |
| OR08 | No process is killed by name; an agent stops only what it started, by its pid. | MANDATORY-PRACTICES P18 | `scripts/hooks/forbidden_commands.py#_kills_by_name` | `scripts/hooks/test_forbidden_commands.py` | |
| OR09 | No recursive delete of a path built from a variable. | MANDATORY-PRACTICES P17 | `scripts/hooks/forbidden_commands.py#_recursive_delete_targets` | `scripts/hooks/test_forbidden_commands.py` | |
| OR10 | An agent writes outside its worktree only under its own scratch directory. | MANDATORY-PRACTICES P16 | `scripts/hooks/own_scratch.py#refusal` | `scripts/hooks/test_own_scratch.py` | |
| OR11 | The tracked tree has one line-ending format, LF. | PB5225 | `scripts/line_endings.py#check` | `scripts/line_endings.py#self_test` | |
| OR12 | Work waits for other work only when they share a MEMBER; a shared file never holds work. | PB6982 | `scripts/orchestrator/inflight.py#hold` | `scripts/selftests/orchestrator/inflight/test_waits.py#case_010_a_note_waits_only_on_a_member_an_active_owner_shares` | |
| OR13 | A document states only what the compiler, a register or another document holds true. | CLAUDE.md rule 6 | `scripts/doc_audits.py#check` | `scripts/doc_audits.py#self_test` | |
| OR14 | The count of kb/Work ids cited in `scripts/orchestrator` only goes down. | docs/rearchitecture/DESIGN-orchestrator-loop.md | `scripts/orchestrator/id_ratchet.py#main` | `scripts/selftests/orchestrator/id_ratchet/test_id_ratchet.py` | `scripts/comment_history.py#violations` (PB6997) |
| OR15 | A conformance test is a program in a clause folder whose header the generator reads; a test written elsewhere is refused. | PROMPT.md §2 | `conformance-suite/harness/generate.py#check_cases` | `conformance-suite/harness/generate.py#self_test` | `scripts/hooks/golden_registered.py#main` (PB6996) |
| OR16 | A fix in a converted emit family is written with `EmitBuilder`, never as raw C# text. | docs/rearchitecture/DESIGN-emit-tree.md; PB6857 | `src/WiseOwl.Cobol.Analyzers/ConvertedFamilyRawTextAnalyzer.cs#ConvertedFamilyRawTextAnalyzer` | `tests/WiseOwl.Cobol.Tests.Unit/ConvertedFamilyRawTextAnalyzerTests.cs` | |
| OR17 | An edition is done only at zero GAP in its traceability inventory; its status is read from the inventory, never claimed. | CLAUDE.md The project | `scripts/spec/edition_status.py#verdict` | `scripts/selftests/spec/edition_status/test_edition_status.py` | |

## Rules only a reader can judge

| Id | Rule | Source | Reviewer |
|---|---|---|---|
| OJ01 | A feature is implemented complete to the spec and its design; a deferral, a GAP or a refused legal source is debt only a recorded decision takes. | CLAUDE.md rule 3 | `.claude/agents/cobol-reviewer.md` |
| OJ02 | A defect is fixed at its root; no workaround, shim, wrapper or alias, and valid COBOL is never changed to avoid a compiler bug. | CLAUDE.md rule 4 | `.claude/agents/cobol-reviewer.md` |
| OJ03 | A design the work shows is wrong is redone, and its doc corrected in the same change. | CLAUDE.md rule 5 | `.claude/agents/cobol-reviewer.md` |
| OJ04 | A claim that something is done, landed or passing carries evidence produced in the session. | CLAUDE.md Prove your work | `.claude/agents/cobol-reviewer.md` |
| OJ05 | A quotation of the standard is never reworded. | PB6973 | `.claude/agents/cobol-reviewer.md` |
| OJ06 | The owner is asked only what the Ownership section reserves for the owner, one bare question at a time. | CLAUDE.md rule 7 | `.claude/agents/cobol-reviewer.md` |
