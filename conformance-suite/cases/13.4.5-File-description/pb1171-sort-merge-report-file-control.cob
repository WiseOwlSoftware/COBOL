      *>--- conformance-case
      *> id: pb1171-sort-merge-report-file-control
      *> rules: [SR-13.18.46.3-3, SR-13.4.5.3-9, SR-14.9.24.3-9,
      *>    SR-14.9.40.3-8, 2002-SR-14.8.36.2-8, 2014-SR-14.9.36.2-8,
      *>    1985-SR-XI.4.4.3-6]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> Control of pb1171-sort-merge-report-file: file-name-3 is not a
      *> report file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1171N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1171N2.RPT".
           SELECT IN1 ASSIGN TO "PB1171N2.IN1".
           SELECT IN2 ASSIGN TO "PB1171N2.IN2".
           SELECT SW ASSIGN TO "PB1171N2.SW".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       FD IN1.
       01 IN1-REC PIC X(3).
       FD IN2.
       01 IN2-REC PIC X(3).
       SD SW.
       01 SW-REC.
          05 K1 PIC 9(3).
       REPORT SECTION.
       RD RPT PAGE LIMIT 60.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IN1
           MOVE "123" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           SORT SW ASCENDING K1 USING IN1 GIVING IN2
           DISPLAY "DONE"
           STOP RUN.
