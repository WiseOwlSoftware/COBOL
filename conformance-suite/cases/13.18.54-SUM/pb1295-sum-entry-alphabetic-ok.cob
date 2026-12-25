      *>--- conformance-case
      *> id: pb1295-sum-entry-alphabetic-ok
      *> rules: [SR-13.18.54.3-2, 2014-SR-13.18.54.2-2,
      *>    2002-SR-13.16.52.2-2, 1985-SR-XIII.3.19.3-1]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      * The control of pb1295-sum-entry-alphabetic: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C275399AEF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1295SUMENTRYALPHABETIC.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF FINAL LINE PLUS 1.
           03  COLUMN 1 PIC 9(4) SUM WK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
