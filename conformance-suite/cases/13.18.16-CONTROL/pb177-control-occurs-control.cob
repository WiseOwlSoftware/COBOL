      *>--- conformance-case
      *> id: pb177-control-occurs-control
      *> rules: [SR-13.18.16.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb177-control-occurs: CR, the group that
      *> contains CT, has no OCCURS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB177N3C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB177N3.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  CG.
           05  CR.
               10  CT PIC X(3) VALUE "AAA".
       REPORT SECTION.
       RD  R-1 CONTROL IS CT.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
