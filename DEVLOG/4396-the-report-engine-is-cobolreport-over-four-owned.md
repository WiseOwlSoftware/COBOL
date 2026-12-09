## Entry 4396 — 2026-12-05 01:26 PST — The report engine is CobolReport over four owned collaborators (PB2316)

The Report Writer engine `CobolReport` was one 1,646-line type (census R0-0021) holding four jobs: the CONTROL hierarchy,
the page model and print device, the presentation of each group, and the SUM counters. The re-probe at the base showed it
unchanged since the census. DESIGN-architecture-review §8.3 planned four owned collaborators behind the entries the emitted
code calls, and that is what landed:

- `ReportControlBreaks` — the CONTROL items, their priors, the break test, the save-current / store-prior exchange of a
  break and of TERMINATE, the footing phase, and the control values a page group sees.
- `PageAdvance` — LINE-COUNTER and PAGE-COUNTER, the page regions and page state, the NEXT GROUP save location, the page
  feed and the print device (the held-back line, the overprint, the travel). It is the one writer of the report file.
- `ReportGroupPresentation` — the group registry, each group's prologue (rolled additions, USE BEFORE REPORTING, SUPPRESS,
  the presence snapshot), the page-fit test and the page advance, the line numbers, NEXT GROUP, GROUP INDICATE and CODE.
- `SumCounters` — the counters and every addition into them, the size error indicator, the resets, the image reads and
  stores.

`CobolReport` (530 lines) keeps every emitted name and writes the order of events of INITIATE, GENERATE and TERMINATE once.
The method bodies moved unchanged; their fields are now read through the collaborator that owns them. No emitted name
changed, and the compiler's edits are comments, so the generated C# cannot differ.

The move took the references with it: 70 inventory rows across 2023, 2002 and 1985 named a moved member at
`ReportWriter.cs#<member>`, and record_verdicts batches re-sited each one (GAP unchanged in every edition). The docs that
named `CobolReport.<moved member>` now name its collaborator. Seven citations the code-citation baseline listed by line
moved with their methods, and they are now written in canonical form, so the baseline shrank by seven.

`ReportEngineCollaboratorDriftTests` holds the boundary: the engine owns each collaborator once and no collection, the four
are internal, only `PageAdvance` writes the file, and only `SumCounters` holds a counter. `ReportRepeatingEntryDriftTests`
now reads the presentation's file for its line-placement guard.

Self-review: the GENERATE path allocated a closure per statement in the first draft (a scope helper taking an `Action`);
it now saves and restores the selector inline. The other ten notes of the group (PB2319 … PB2396) are separate extractions
in other files and were left for the next agent.

**The replay (wave 20262329 A).** The first landing attempt (wave 20262277 A) was reverted because the gate audit CODE READ
LANDING, added after this branch gated, found 71 stored 1985 code reads naming moved members. The replay cherry-picked
8441189687 onto main 054f7bf97f. Three conflicts resolved: DESIGN-architecture-review §8.3 kept main's rows and took the
landed CobolReport row; GR-14.9.49.4-4 and 2002-GR-13.16.55.3-8 were re-sited by record_verdicts batches; the citation
baseline was rewritten (1807 to 1800). `runtime-message-2023-ratchet.json` moves its 14 ReportWriter.cs messages to 9 in
ReportWriter.cs, 2 in ReportGroupPresentation.cs and 3 in SumCounters.cs (moved, not new). The landing check now counts
72 reads: 9 pure moves were re-sited with `code_reads.py resite` (each member's text the same at the read's pin and now),
and 63 owe a re-read by a reader and a refuter, because the moved bodies now read their fields through the collaborator
that owns them. That re-read is a code-read fleet step; until it is imported the branch does not pass CODE READ LANDING.

**The 1985 re-reads the move owed (account 2, 2026-12-05).** The 63 1985 rows whose code-location named a moved
ReportWriter.cs member were read again at this branch's head 575132cefd by eight Opus readers and eight refuters
(workflow wf_da9f324e-da3, harness `E:/COBOL-coord/scratch/reread-1985-pb2316/`), each decided fresh from the 1985 text
with probes at `--std 85`, and imported with `code_reads.py import --replace` (12 code-locations re-sited after the pure
move). All 63 CONFORM; the refuters upheld 61 and marked two DOUBTFUL. `1985-GR-XIII.3.10.8-6` rests on the recorded
determination D-85-TERMINATE-BREAK (kb/Work PB5824). `1985-GR-XIII.3.10.10-3`, a NEXT PAGE report footing when the
current page holds no report group, rests on a reading no ruling records yet: filed as kb/Work PB6778.
`code_reads.py --check 1985`: GREEN.

