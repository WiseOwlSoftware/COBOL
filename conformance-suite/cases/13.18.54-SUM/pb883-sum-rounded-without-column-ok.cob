*>--- conformance-case
*> id: pb883-sum-rounded-without-column-ok
*> rules: [SR-13.18.54.3-3, GR-13.18.54.4-3, 2014-SR-13.18.54.2-3]
*> accept: {from: 2014}
*> requires: [A.4.11]
*> source-format: free
*>---
      *> The control of pb883-sum-rounded-without-column: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2474699B2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb883n1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9V99 VALUE 1.55.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
       01 CFT TYPE CF FINAL LINE PLUS 1.
          02 CF-S COLUMN 1 PIC 9999 SUM WS-A ROUNDED.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
