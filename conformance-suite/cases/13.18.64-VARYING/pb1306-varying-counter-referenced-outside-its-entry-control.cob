      *>--- conformance-case
      *> id: pb1306-varying-counter-referenced-outside-its-entry-control
      *> rules: [SR-13.18.64.3-2, 2014-SR-13.18.64.2-2,
      *>    2002-SR-13.16.62.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR2: "This definition of data-name-1 may be
      *> referenced only within the current entry or a subordinate
      *> entry."
      *> The control of
      *> pb1306-varying-counter-referenced-outside-its-entry: K is
      *> referenced only in its own entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1306N3C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1306n3c.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3
                   VARYING K SOURCE K.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 SOURCE WS-X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DET-A.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "GENERATED".
           STOP RUN.
