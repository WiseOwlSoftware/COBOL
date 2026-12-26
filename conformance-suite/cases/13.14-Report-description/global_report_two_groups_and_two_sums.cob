      *>--- conformance-case
      *> id: global_report_two_groups_and_two_sums
      *> rules: [2002-GR-13.12.3-1, 2014-GR-13.14.3-1, GR-13.14.4-1,
      *>    2002-SR-13.13.2-10, 2014-SR-13.15.2-10, SR-13.15.3-10,
      *>    2002-GR-14.8.15.3-5, 2002-GR-14.8.15.3-1,
      *>    2014-GR-14.9.15.3-1, GR-14.9.16.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.14.4 GR1: "If GLOBAL is specified, report-name-1 and
      *> all its constituent report groups, its PAGE-COUNTER and
      *> LINE-COUNTER, and any sum counters defined in report-name-1
      *> are global." The contained program names each of two detail
      *> groups and each of two sum counters of the containing
      *> program's report.
      *> DERIVATION. DET-1 is the first body group, on FIRST DETAIL 3.
      *> DET-2 is LINE PLUS 2, on 5. Each GENERATE adds A (5) to SUM-A
      *> and B (7) to SUM-B: 10 and 14 after the two.
      *> Fails if only the first group or the first sum counter is
      *> global.
      *> §2023:13.15.3 SR10: "Every elementary entry with a COLUMN
      *> clause shall also contain either a SOURCE, VALUE or SUM
      *> clause." SUM-A and SUM-B have COLUMN and SUM, the entries of
      *> the details COLUMN and SOURCE. Fails if one is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLRPT2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "GLRPT2.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT GLOBAL REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 5.
       01  B PIC 9 VALUE 7.
       REPORT SECTION.
       RD  R1 GLOBAL CONTROL IS FINAL
           PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 25.
       01  DET-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 9 SOURCE IS A.
       01  DET-2 TYPE DE LINE PLUS 2.
           02  COLUMN 1 PIC 9 SOURCE IS B.
       01  TYPE CF FINAL LINE PLUS 1.
           02  SUM-A COLUMN 1 PIC 99 SUM A.
           02  SUM-B COLUMN 5 PIC 99 SUM B.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           CALL "GLRPT2C".
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLRPT2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       C-1.
           GENERATE DET-1.
           MOVE LINE-COUNTER TO N-E.
           DISPLAY "DET-1 ON LINE " N-E.
           GENERATE DET-2.
           MOVE LINE-COUNTER TO N-E.
           DISPLAY "DET-2 ON LINE " N-E.
           MOVE SUM-A TO N-E.
           DISPLAY "SUM-A " N-E.
           MOVE SUM-B TO N-E.
           DISPLAY "SUM-B " N-E.
           EXIT PROGRAM.
       END PROGRAM GLRPT2C.
       END PROGRAM GLRPT2.
