      *>--- conformance-case
      *> id: flag_02_all_terminate_varying_control
      *> rules: [2014-GR-7.3.11.3-4, GR-7.3.14.4-4]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) a: "ALL: All of the
      *> options apply." f: "A TERMINATE statement shall be flagged if
      *> the report being terminated contains a VARYING clause."
      *> The report has none. The directive is the same: the control of
      *> flag_02_all_terminate_varying, which fails when the marked
      *> line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF07C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P3BF07C.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD F1 REPORT IS R1.
       REPORT SECTION.
       RD R1.
       01 D1 TYPE DETAIL.
          05 LINE PLUS 1.
             10 COLUMN 1 PIC X VALUE "A" OCCURS 2 STEP 2.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           INITIATE R1
           GENERATE D1
       >>FLAG-02 ALL ON
<<         TERMINATE R1
           CLOSE F1
           DISPLAY "END"
           STOP RUN.
