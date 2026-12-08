# PB6812 measured (Debug build, `cobol check-batch` serial, counters in `ParsePass` and `ParseToFixpoint` in a scratch build)

| Question | Result |
|---|---|
| SLL fallbacks on valid source (LL pass ends with no syntax error) | 0 of 703 passes over 700 suite programs; 225 SLL failures, every one a program with a real syntax error |
| Parses per program | 1.00 (703 passes, 702 gate fixpoints; about 1,500 programs over three sets) |
| Gate rounds beyond the first | 1 fixpoint in about 1,100 needed more than one pass (5 refused rounds, then a clean SLL round) |
| Cost of the discarded SLL pass, 400 negative suite programs | 70 ms of 3,583 ms main parse (2 percent); the LL pass 839 ms |
| Late-error program, 3,200 lines, one error near the end | SLL failed pass 612 ms, LL pass 562 ms, a clean parse of the same program 479 ms: the discarded prefix is about half the parse |
| LL-only (SLL skipped) over the same sets | 20 percent slower overall (4,299 ms against 3,551 ms negatives; 2,803 against 2,534 debugging-line set) |

Conclusions. Fix shape (a) already holds on the corpus. (b) saves a failed SLL pass only in the one fixpoint in 1,100 that has a second round, and loses the 20 percent where the second round is clean (the usual outcome of a freed word), so it is not made. The failed prefix of a late-error program is the cost of learning that the program has an error; no behavior-neutral way to resume a bailed SLL parse in LL exists (BailErrorStrategy discards the tree, and SLL success below the error is not evidence LL agrees). PB6812 stays open for that residual, narrowed.

The dominant cost of an error program is elsewhere: each syntax error in the LL pass costs time proportional to the program (a 25-paragraph program with 14 errors: 8.5 s; 100 paragraphs, 20 errors: 39 s; stack samples show `CobolErrorStrategy.Report` -> `ReservedProcedureName` -> `ReadsWithTheWordAsAProcedureName` -> `CobolParserCoreBase.Reading`, an ANTLR `ParserInterpreter` prediction over the stream), which is PB6813.
