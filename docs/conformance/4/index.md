---
heading: "## 4. Documented non-support facilities (§2023:4.2.6 / §2023:4.2.7 / §2023:4.2.13)"
---
The following facilities are **not implemented** (commit and rollback only for the sequential organizations, item 2),
and every element of each is **recognized and refused or
warned BY NAME** — never a generic parse error, and never silently accepted. Which of the two it is follows from
WHICH annex licenses the decline, and the distinction is normative, not stylistic:

* A **processor-dependent** element (Annex A.3, §2023:4.2.6) may be accepted, and §2023:4.2.6 ¶3 makes the compile-time
  **warning mechanism** mandatory — so the STANDARD-1 *phrase* of the RECORD DELIMITER
  clause is accepted-inert with a named **Warning** (COBOL1778) and the program still runs.
* An **optional** element (Annex A.4, §2023:4.2.7) is different: A.4.1 says an implementation "shall accept the syntax
  and provide the functionality for an optional element **only when support for that language element is claimed
  by the implementor**". For a module, or the part of one, that §5 does not claim, accepting the syntax is itself the
  non-conformance — so those elements are refused by name with an **Error**: **COBOL1560 / 1707** (screen
  handling, A.4.2, its exception-name EC-SCREEN included). All of them emit through the ONE declined-element seam,
  `EditionContext.Declined`, whose refuse rule (`EditionContext.Refuses`) chooses the channel from the descriptor's
  severity. `--permissive` moves none of them: an inert screen `ACCEPT` would be re-read as the device ACCEPT and
  move the wrong data. The VALIDATE facility (A.4.14) is claimed; item 3 documents it, with the guard COBOL7363 (an Error: validating part of
  an operand would call a record valid that the standard calls invalid), which no known program draws.
