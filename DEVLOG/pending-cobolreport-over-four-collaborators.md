## The report engine is CobolReport over four owned collaborators (PB2316)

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
