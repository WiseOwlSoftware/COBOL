- **D-LOST-RECORDS — a report on standard error where the standard takes records away and nothing in the program can tell** (implementor's choice of a report; the
  outcome itself is the standard's or another entry's). Records are never lost silently: where no I-O status, exception condition or USE procedure says it, the run
  unit writes one line to standard error and goes on. The report changes no item, no control flow and no termination status. Four rules reach it:
  - **A GIVING file that did not get every record.** Each record of a SORT "is written as if a WRITE statement without any optional phrases had been executed"
    (§2023:14.9.40.4 GR15b; MERGE: §2023:14.9.24.4 GR12b). An invalid key ('21', '22') is no fatal condition, and with no USE procedure "control is transferred to the
    end of the input-output statement" (§2023:9.1.14 GR4), the WRITE; the SORT goes on, and the as-if CLOSE (GR15c) then sets '00'. So the FILE STATUS item cannot
    hold the failure after the statement: the standard's means to see it is a USE procedure for the file, which runs for every such WRITE. The same holds for the
    boundary violation ('34', '24'), after which the file is closed. With no USE procedure the report gives the file, the number of records it did not get and the
    first I-O status. A MERGE that such a WRITE terminates (GR12b) makes no CLOSE, so a FILE STATUS item tells the program and nothing is reported; without the
    clause it is.
    **The key order.** §2023:14.9.40.3 SR9 asks the first key of a SORT that gives an indexed file to be ASCENDING and to have the place and the size of the prime record
    key, and nothing about its class. A signed numeric key meets it, and its order (algebraic, §2023:14.9.40.4 GR8) is not the order of the alphanumeric record key: the
    records whose key bytes are not in ascending order have '21' (§2023:14.9.51.4 GR42a). Such a SORT is legal, and where the bytes of its keys do ascend it writes
    every record, so it is not refused.
  - **A USING file read in part.** A relative file whose next record number has more digits than its RELATIVE KEY item gives the as-if READ the at end condition '14'
    (§2023:9.1.13.4 GR2). The AT END phrase of that READ takes it and ends the transfer (§2023:14.9.40.4 GR12b, §2023:14.9.24.4 GR7b), no USE procedure runs, and the
    as-if CLOSE sets '00'.
  - **The ROLLBACK a fatal condition causes.** With checking not enabled, a fatal I-O status of a file under APPLY COMMIT executes a ROLLBACK "unconditionally"
    (§2023:14.6.13.1.3 GR8), which restores the FILE STATUS items too (§2023:14.9.36.4 GR3). So the item holds what it held at the last COMMIT, not the fatal
    status: a READ of the closed file leaves '00' there, not '47', and a CLOSE '00', not '42'. A USE procedure runs before the ROLLBACK and sees the status. The report
    gives the file and the status, whether or not a USE procedure ran, since the program did not write the ROLLBACK. Where nothing was changed since the last COMMIT,
    it says that the COMMIT stands and no change is taken back.
  - **A RELEASE that releases nothing**: outside the range of an input procedure of a SORT of the file with checking for EC-FLOW-RELEASE not enabled
    (D-FATAL-UNCHECKED), or at COBOL-85 with a size outside the record range (D-SORT-RELEASE-SIZE-85). RELEASE has no I-O status. One report to a sort file and
    reason in a run unit. From COBOL-2002 a record outside the range is released (D-SMA (c)), so nothing is lost or reported.

  A message keeps the standard's outcome and still tells the person who runs the program. A failure of the
  implicit CLOSE or COMMIT at the end of the run unit is reported in the same way. <!-- maintainers: Runtime: `LostRecords`. Witnesses: `conformance-test:LostRecordsReportTests` (each report, with a control that has none),
  `conformance:cases/14.9.40-SORT/sort_giving_indexed_in_signed_key_order`, `conformance:cases/14.9.40-SORT/sort_using_ends_at_a_too_large_record_number`, their
  COBOL-85 twins in `XI.4.4@1985-SORT-STATEMENT`, and
  `conformance:wiseowl/cases/14.6.13.1.3-Fatal-exception-conditions/item8_restores_the_file_status_without_a_use`. -->
