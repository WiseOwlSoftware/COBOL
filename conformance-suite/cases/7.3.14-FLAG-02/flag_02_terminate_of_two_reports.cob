      *>--- conformance-case
      *> id: flag_02_terminate_of_two_reports
      *> rules: [GR-7.3.14.4-4, 2014-GR-7.3.11.3-4]
      *> accept: {from: 2014}
      *> flag: {kind: directive, at: {from: 2014}}
      *> control: flag_02_terminate_of_two_reports_control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:7.3.14.4 GR4 (§2014:7.3.11.3 GR4) f: "A TERMINATE
      *> statement shall be flagged if the report being terminated
      *> contains a VARYING clause." Only the second report of the
      *> statement has the clause. In the control, neither report of the
      *> statement has it.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that looks at the first
      *> report alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F2T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M103F2T-1.dat".
           SELECT F2 ASSIGN TO "M103F2T-2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 REPORT IS R1.
       FD F2 REPORT IS R2.
       REPORT SECTION.
       RD R1.
       01 D1 TYPE DETAIL.
          05 LINE PLUS 1.
             10 COLUMN 1 PIC X VALUE "A".
       RD R2.
       01 D2 TYPE DETAIL.
          05 LINE PLUS 1.
             10 COLUMN 1 PIC X VALUE "B" OCCURS 2 STEP 2
                VARYING V1 FROM 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           INITIATE R1 R2
           GENERATE D1
           GENERATE D2
       >>FLAG-02 TERMINATE-WITH-VARYING ON
<<         TERMINATE R1 R2
           CLOSE F1 F2
           DISPLAY "END"
           STOP RUN.
