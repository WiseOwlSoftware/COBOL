- **D-SMA — the sort-merge STATEMENT exception conditions (§2023:14.9.40.4 GR9, GR10, GR12 b), GR13; §2023:14.9.24.4 GR6,
  GR7, GR8, GR12; §2023:13.18.43.4 GR14b, GR19 b); §2023:14.6.13.1.1; §2023:14.6.13.1.3 GR2)**: three readings. **(a) Which
  condition a statement raises when it detects two.** A RETURN inside an executing input procedure fails both
  §2023:14.9.40.4 GR10 (EC-SORT-MERGE-ACTIVE) and §2023:14.9.34.4 GR1 (EC-FLOW-RETURN, "any other time"); a RELEASE inside an
  output procedure fails GR13 / MERGE GR8 and §2023:14.9.32.4 GR1. §2023:14.6.13.1.1: "if more than one exception is detected
  during the execution of a statement, the one that is set to exist is undefined". Wise Owl COBOL raises
  **EC-SORT-MERGE-ACTIVE** when it is enabled — the rule written for exactly that range — and the EC-FLOW-* name only
  when it is not; a RELEASE's record-range test (EC-SORT-MERGE-RELEASE) comes last. The order does not touch EC-SORT-MERGE-RETURN
  (§2023:14.9.34.4 GR3), which a RETURN after the at end condition raises. **The survey behind (a)**
  (GnuCOBOL, then IBM / Micro Focus; GnuCOBOL measured on `cobc` 3.2.0 and read
  from the 3.2 source, `libcob/fileio.c` and `libcob/exception.def`): **GnuCOBOL** lists all seven EC-SORT-MERGE
  names but raises exactly one, EC-SORT-MERGE-FILE-OPEN (a USING/GIVING file that fails its implicit OPEN with a '4x'
  status); it raises no -ACTIVE, -RELEASE, -RETURN or -SEQUENCE (its source marks the MERGE sequence test a FIXME) and
  no EC-FLOW-RELEASE or EC-FLOW-RETURN, with `-debug` as without. So it has no order to follow. What it does with the
  misplaced statements is a by-product of its sort store with no check behind it: a RETURN in an input procedure takes
  the record the SORT still owes its output procedure (the output procedure then meets end of file at once, a lost
  record), a RELEASE in an output procedure is kept when it comes before the first RETURN and is a run-time error '30'
  after a RETURN, and a nested SORT of another file runs. **IBM Enterprise COBOL** documents the restrictions (an input
  or output procedure must not contain SORT or MERGE; a called program cannot issue SORT, MERGE, RELEASE or RETURN)
  without a condition or a result. **Micro Focus** documents one fatal run-time error, COBRT099 "Illegal operation in
  SORT/MERGE module", for a RELEASE outside the input procedure and a RETURN outside the output procedure alike. Of
  the three, the one that names the condition (Micro Focus) names a single failure for both rules, and none of the
  three orders two conditions (the ISO exception-checking model of §2023:14.6.13 is Wise Owl COBOL's own to realise), so the
  determination is: -ACTIVE first. The same survey leaves (c) as it is: the answer with checking off is
  the implementor's, and GnuCOBOL's depends on the state of its store and loses a record or adds one, where
  this compiler's answer (a RETURN in an input procedure answers at end, a RELEASE in an output procedure is not
  kept) is deterministic. <!-- maintainers: Golden
  `conformance:wiseowl/cases/14.9.40-SORT/pb1571_sort_merge_active_vs_flow` pins (a) at source level, with the EC-FLOW names
  raised where -ACTIVE is not enabled and EC-SORT-MERGE-RETURN (GR3) unpre-empted. The dispositions with no USE procedure are pinned by `SortMergeActiveUndeclaredDispositionTests`. -->
  With no USE procedure, a RETURN or RELEASE that raises the condition ends the run unit abnormally; a nested SORT that raises it is itself ended and the
  run unit continues at COBOL-2023, and below it ends the run unit abnormally too (see (b)).
  **(b) The disposition when the SORT or MERGE itself raises a condition** (EC-SORT-MERGE-FILE-OPEN,
  -SEQUENCE, -RELEASE of the implicit USING release, -ACTIVE at a nested SORT/MERGE — and any other fatal condition
  its own execution raises, such as an EC-LOCALE-* from a locale-collated key): §2023:14.6.13.1.3 GR2 hands it to the verb, and
  each verb rule says the statement terminates (MERGE GR6/GR7/GR12, SORT GR12 b)) or its results are undefined (SORT
  GR9, GR10, GR13). The applicable declarative runs, the statement is terminated, and the run unit continues — the
  reading D-SORT-IMPLICIT-TRANSFERS applies to I-O statuses. **⛔ ONLY AT `--std 2023`**: §2023:14.6.13.1.3 GR2 is new in 2023.
  §2014:14.6.12.1.2 and §2002:14.5.12.1.2 have no item for a MERGE or SORT statement: a fatal exception condition with
  checking enabled and an applicable declarative runs it and, "If execution of the declarative completes normally the
  execution of the run unit is terminated abnormally" (item 2); with no declarative a `>>PROPAGATE ON` directive
  propagates it (item 3) and otherwise the run unit is terminated abnormally (item 4). At `--std 2002` and `2014`
  therefore a checked fatal condition of a SORT or MERGE, or of an OPEN, READ, WRITE or CLOSE it implies, is disposed of as that
  of every other statement is; the verbs' own sentences (the statement terminates, the
  results are undefined) say what the statement does, and the fatal exception procedure decides the run unit. With
  checking off the edition-independent rules of this entry apply unchanged. <!-- maintainers: `DialectBehavior.SortMergeStatementDisposesItsFatalConditions`; the implicit-transfer hooks are
  `__IoCheckEc` without `__verbRule`. Goldens `pb5612_*_by_edition`,
  `pb5612_sort_file_open_fatal_2002`, `pb5612_sort_fatal_io_propagates_2002`. --> A terminated statement performs none of
  its remaining implicit functions (D-SORT-IMPLICIT-TRANSFERS (d)), with one rule that names its own closing: §2023:14.9.24.4 GR6 sets
  EC-SORT-MERGE-SEQUENCE to exist and says "all files associated with the MERGE statement are closed". With an OUTPUT
  PROCEDURE the USING files' as-if CLOSE is GR7c's, after the procedure, so Wise Owl COBOL closes each USING file still open
  when EC-SORT-MERGE-SEQUENCE ends the MERGE (no USE procedure for that CLOSE, the I-O status stored): the program's own
  CLOSE of a USING file afterwards is a CLOSE of a file not open, status '42', with GIVING and with an OUTPUT
  PROCEDURE alike. <!-- maintainers: golden `pb1036_sort_merge_statement_ec` leg G, at 2023; `g2mrgs6-merge-sequence-closes` at 2002 and its 2023 twin, both
  legs. --> Any other termination leaves the USING file as D-SORT-IMPLICIT-TRANSFERS says. **The size an implicit USING release tests**: "If the size of the record read
  from the file referenced by file-name-2 is larger than the largest record allowed in the file description entry for file-name-1", the
  condition is set to exist and the statement is terminated (§2023:14.9.40.4 GR12 b), §2023:14.9.24.4 GR7 b), §2014:14.9.36.3 GR12 b), §2014:14.9.23.3 GR7,
  §2002:14.8.36.3 GR11 b), §2002:14.8.23.3 GR7, in the same words). The size of the record read is the number of bytes of the record in the
  file, as in the READ rule itself: "If the number of bytes in the record that is read is greater than the maximum size
  specified by the record description entries for file-name-1, the record is truncated on the right to the maximum size" (§2023:14.9.30.4 GR14 and GR15,
  §2014:14.9.29.3 GR14, §2002:14.8.29.3 GR13). The other reading, the size after that truncation, would leave the sentence nothing to say, because
  §2023:14.9.40.3 SR5 and §2023:14.9.24.3 SR3 refuse, at compile time, a USING file whose largest described record is larger than the sort-merge
  file's. The record released is the record as the implicit READ obtained it: "Each record is obtained as if a READ
  statement … had been executed", so a record longer than the USING file's maximum that the sort-merge file allows is released truncated to that
  maximum, as a READ statement delivers it. <!-- maintainers: Goldens `conformance:cases/14.9.40-SORT/pb8111_sort_using_record_size`,
  `conformance:cases/14.9.24-MERGE/pb8111_merge_using_record_size`, `conformance:wiseowl/cases/14.9.40-SORT/pb8111_using_record_truncated_by_read` and
  `conformance:wiseowl/cases/14.9.40-SORT/pb8111_using_line_longer_than_sort_record`. --> The same names raised by a RELEASE or RETURN statement keep the general fatal
  disposition (§2023:14.6.13.1.3 GR5/7)), since the executed statement is not a SORT or MERGE. **(c) With checking off**
  nothing is raised (§2023:14.6.13.1.1) and the statement proceeds: an open USING/GIVING file meets its implicit OPEN's
  '41', an out-of-range record is released as shaped (a DEPENDING ON size slices or space-extends the record area as
  the lenient reference modification `(1:size)` would, and a USING record larger than the sort-merge file's largest is released as the
  implicit READ truncated it; at COBOL-2002 and later only — COBOL-85's RELEASE is unsuccessful,
  D-SORT-RELEASE-SIZE-85), an out-of-order MERGE input merges in stream order, and a
  nested SORT/MERGE runs. The permission is the general rule for a fatal exception condition whose checking is not
  enabled, and all of these are fatal: "the implementor defines whether or not execution will continue, how it will
  continue, and how any receiving operands are affected" (§2002:14.5.12.1.2 GR5, §2014:14.6.12.1.2 GR5, §2023:14.6.13.1.3 GR8).
  The statements' own rules agree where they call the results undefined (SORT GR9, GR10 and GR13, MERGE GR6 and GR8).
  They do not all do so: an out-of-range RELEASE "is unsuccessful" (§2023:13.18.43.4 GR14b and GR19b) and a MERGE that meets
  an open file "terminates" (GR7, GR12), so for those two the general rule is the only ground. <!-- maintainers: golden
  `conformance:cases/13.18.43-RECORD/pb1036_sort_merge_statement_ec`. -->
