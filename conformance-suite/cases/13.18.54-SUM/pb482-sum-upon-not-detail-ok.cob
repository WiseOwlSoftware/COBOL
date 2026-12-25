      *>--- conformance-case
      *> id: pb482-sum-upon-not-detail-ok
      *> rules: [SR-13.18.54.3-7, 2014-SR-13.18.54.2-7,
      *>    2002-SR-13.16.52.2-6, 1985-SR-XIII.3.19.3-2]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      * The control of pb482-sum-upon-not-detail: the same program without
      * the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2CAFD0C52.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb482n3.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 99 VALUE 11.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
       01 CFT TYPE CF FINAL LINE PLUS 1.
          02 COLUMN 7 PIC 9999 SUM WS-A UPON DET-A.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
