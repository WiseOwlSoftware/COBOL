      *>--- conformance-case
      *> id: sum-in-a-detail-of-a-control-footing-entry-control
      *> rules: [2002-SR-13.16.52.2-3, 2014-SR-13.18.54.2-4,
      *>    SR-13.18.54.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of sum-in-a-detail-of-a-control-footing-entry: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SMDETCFC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "smdetcf.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  K1 PIC 9 VALUE 1.
       01  K2 PIC 9 VALUE 1.
       01  WA PIC 99 VALUE 5.
       REPORT SECTION.
       RD  R1 CONTROLS ARE K1 K2.
       01  D1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC 99 SOURCE WA.
           03 COLUMN 5 PIC 999 SUM T3.
       01  D2 TYPE DE LINE PLUS 1.
           03 T3 COLUMN 1 PIC 99 SOURCE WA.
       01  TYPE CF K2 LINE PLUS 1.
           03 T2 COLUMN 1 PIC 999 SUM WA.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
