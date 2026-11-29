## A directive inside an EVALUATE, SEARCH or OPEN phrase now draws COBOL2344 (PB6387)

DirectivePlacementPass.IsContainer treated every parse rule named `...Clause` as a boundary in every division. Four
procedure-division statement phrases carry such names (evaluateWhenClause, searchWhenClause, searchAllWhenClause,
openClause), so `>>PUSH ALL`, `>>POP ALL`, `>>FLAG-02` and `>>FLAG-14` written before WHEN or between OPEN's file
groups were taken as sitting between clauses and drew nothing, though no statement boundary lies there
(§2023:7.3.22.3 SR3, §2023:7.3.15.3 SR1).

Fix: IsContainer, the one predicate both walks of InnermostContainer use, counts a `...Clause` rule as a container only
when no StatementContext encloses it. Data, environment and identification clauses, and the procedure-division header's
own clauses, are unchanged. Probe: PushPopAllPlacementTests.StatementPhrases_AreInsideTheStatement (5 inline cases:
EVALUATE WHEN, SEARCH after the subject, SEARCH WHEN condition, SEARCH ALL WHEN condition, OPEN group) each draw one
COBOL2344 naming the statement; the same program with the directive between statements draws none. A gap just after a
nested statement (AT END DISPLAY ... then WHEN) stays a boundary, as for IF X = 1 followed by a directive.

Tests: PushPopAllPlacementTests plus the Directive-named unit tests, 705 passed, 0 failed. Build 0 warnings, 0 errors.
