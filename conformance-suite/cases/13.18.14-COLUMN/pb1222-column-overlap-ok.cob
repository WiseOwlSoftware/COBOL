      *>--- conformance-case
      *> id: pb1222-column-overlap-ok
      *> rules: [SR-13.18.14.3-8, 2014-SR-13.18.14.2-8,
      *>    2002-SR-13.16.14.2-8, 1985-SR-XIII.3.11.3-2]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      * The control of pb1222-column-overlap: the same program without the
      * violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2628BB8BF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222COLUMNOVERLAP.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(5) VALUE "AAAAA".
           03  COLUMN 6 PIC X(2) VALUE "BB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
