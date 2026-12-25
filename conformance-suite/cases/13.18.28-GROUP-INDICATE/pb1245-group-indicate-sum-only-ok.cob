*>--- conformance-case
*> id: pb1245-group-indicate-sum-only-ok
*> rules: [SR-13.18.28.3-1, 2014-SR-13.18.28.2-1,
*>    2002-SR-13.16.26.2-1]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
      *> The control of pb1245-group-indicate-sum-only: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2A81CE07D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB1245NS.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WN PIC 9(3) VALUE 1.
       REPORT SECTION.
       RD  R.
       01  DA TYPE DETAIL LINE PLUS 1.
           03 COLUMN 1 PIC ZZ9 SUM WN.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE. INITIATE R.
           GENERATE DA.
           TERMINATE R. CLOSE RPT-FILE. STOP RUN.
