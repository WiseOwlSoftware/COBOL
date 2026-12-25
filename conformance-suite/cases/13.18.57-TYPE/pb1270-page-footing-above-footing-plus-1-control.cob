      *>--- conformance-case
      *> id: pb1270-page-footing-above-footing-plus-1-control
      *> rules: [GR-13.18.57.4-7, 2014-GR-13.18.39.3-1,
      *>    2014-GR-13.18.39.3-2, 2014-GR-13.18.57.3-7,
      *>    2002-GR-13.16.37.3-2, GR-13.18.39.4-2,
      *>    2002-GR-13.16.55.3-7]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb1270-page-footing-above-footing-plus-1: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFABOVEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pfabove.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 2
           FIRST DETAIL 5 LAST DETAIL 10 FOOTING 12.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
       01  PF1 TYPE PF LINE 13.
           03  COLUMN 1 PIC X VALUE "P".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
