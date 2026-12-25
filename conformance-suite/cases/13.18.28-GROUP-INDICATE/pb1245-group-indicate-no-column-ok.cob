      *>--- conformance-case
      *> id: pb1245-group-indicate-no-column-ok
      *> rules: [SR-13.18.28.3-1, 2014-SR-13.18.28.2-1,
      *>    2002-SR-13.16.26.2-1, 1985-SR-XIII.3.13.3-1, SR-13.15.3-11]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      * The control of pb1245-group-indicate-no-column: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2028BAF45.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB1245NC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WA PIC X(5) VALUE "AAAAA".
       01  WB PIC X(5) VALUE "BBBBB".
       REPORT SECTION.
       RD  R.
       01  DA TYPE DETAIL LINE PLUS 1.
           03 WX COLUMN 1 PIC X(5) SOURCE WA GROUP INDICATE.
           03 COLUMN 10 PIC X(5) SOURCE WB.
       PROCEDURE DIVISION.
       MAIN-P0.
           OPEN OUTPUT RPT-FILE. INITIATE R.
           GENERATE DA.
           TERMINATE R. CLOSE RPT-FILE. STOP RUN.
