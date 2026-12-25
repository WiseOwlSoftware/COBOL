      *>--- conformance-case
      *> id: 2014-SR-14_9_23_2-9-3-control
      *> rules: [2014-SR-14.9.23.2-9, 2002-SR-14.8.23.2-9,
      *>    SR-14.9.24.3-9]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_23_2-9-3: U1, a file with no REPORT
      *> clause, stands for RPF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRPTUC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.dat".
           SELECT RPF ASSIGN TO "RPF.dat".
           SELECT U2 ASSIGN TO "U2.dat".
           SELECT U1 ASSIGN TO "U1.dat".
           SELECT G1 ASSIGN TO "G1.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-REC.
          05 SW-K PIC 99.
          05 SW-X PIC X(2).
       FD RPF REPORT IS RPT.
       FD U1.
       01 U1-REC PIC X(4).
       FD U2.
       01 U2-REC PIC X(4).
       FD G1.
       01 G1-REC PIC X(4).
       REPORT SECTION.
       RD RPT.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT U1 U2.
           CLOSE U1 U2.
           MERGE SW ASCENDING KEY SW-K USING U1 U2 GIVING G1.
           DISPLAY "DONE".
           STOP RUN.
