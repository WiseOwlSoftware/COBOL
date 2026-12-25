      *>--- conformance-case
      *> id: pb1171-report-fd-record-entry-ok
      *> rules: [2002-SR-13.3.4.2-7, 2014-SR-13.4.4.2-7, SR-13.4.5.3-8,
      *>    1985-SR-XIII.3.2.3-4]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb1171-report-fd-record-entry:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1171N3-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1171N3-C.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       REPORT SECTION.
       RD RPT PAGE LIMIT 60.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPF
           INITIATE RPT
           GENERATE DL
           GENERATE DL
           TERMINATE RPT
           CLOSE RPF
           STOP RUN.
