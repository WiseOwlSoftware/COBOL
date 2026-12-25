      *>--- conformance-case
      *> id: pb482-sum-addend-not-numeric-ok
      *> rules: [SR-13.18.54.3-5, 2014-SR-13.18.54.2-5,
      *>    2002-SR-13.16.52.2-4, 1985-SR-XIII.3.19.3-1]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      * The control of pb482-sum-addend-not-numeric: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C28517E124.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb482n1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-TXT PIC 9(4) VALUE 1234.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
       01 CFT TYPE CF FINAL LINE PLUS 1.
          02 COLUMN 7 PIC 9999 SUM WS-TXT.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           STOP RUN.
