      *>--- conformance-case
      *> id: page-heading-reaches-first-detail-control
      *> rules: [2002-GR-13.16.37.3-2, 2014-GR-13.18.39.3-2,
      *>    GR-13.18.39.4-2, 2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of page-heading-reaches-first-detail: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PHREACHC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "phreach.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 2
           FIRST DETAIL 5 LAST DETAIL 10 FOOTING 12.
       01  PH1 TYPE PH LINE 4.
           03  COLUMN 1 PIC X VALUE "P".
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
