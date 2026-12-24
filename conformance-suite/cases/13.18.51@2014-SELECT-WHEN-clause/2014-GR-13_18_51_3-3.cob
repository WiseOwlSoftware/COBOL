      *>--- conformance-case
      *> id: 2014-GR-13_18_51_3-3
      *> rules: [2014-GR-13.18.51.3-3]
      *> accept: [2014]
      *> requires: [A.1-184-ebcdic, A.3-27, A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.51.3 GR3 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D51FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "d51fm.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT F ASSIGN TO "d51fm.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  R.
       01  R-REC PIC X(5).
       FD  F CODE-SET IS AL1.
       01  F-FIRST SELECT WHEN IS-A.
           05  K1 PIC X.
               88  IS-A VALUE "A".
           05  T1 PIC X(4).
       01  F-SECOND SELECT WHEN IS-A-OR-B.
           05  K2 PIC X.
               88  IS-A-OR-B VALUE "A" "B".
           05  N2 PIC 9(8) COMP.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT R
           MOVE X"C1C2C3C4C5" TO R-REC
           WRITE R-REC
           CLOSE R
           OPEN INPUT F
           READ F AT END CONTINUE END-READ
           IF T1 = "BCDE"
               DISPLAY "FIRST ENTRY"
           ELSE
               DISPLAY "OTHER ENTRY"
           END-IF
           CLOSE F
           STOP RUN.
