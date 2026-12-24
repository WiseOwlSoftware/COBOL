      *>--- conformance-case
      *> id: 2014-GR-13_18_24_3-6
      *> rules: [2014-GR-13.18.24.3-6]
      *> accept: [2014]
      *> requires: [2014-A.3-10, 2014-A.3-11, 2014-A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.24.3 GR6 (FORMAT clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> NUMERIC selects binary and floating-point items.
      *> portable: unverified
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D6NUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d6num.dat" ORGANIZATION SEQUENTIAL.
           SELECT G ASSIGN TO "d6num.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD VARYING FROM 1 TO 80 CHARACTERS
           FORMAT NUMERIC DATA.
       01  F-REC.
           05 F-ZONED PIC 9(3).
           05 F-LONG  USAGE BINARY-LONG SIGNED.
           05 F-FLOAT USAGE FLOAT-BINARY-64.
       FD  G RECORD VARYING FROM 1 TO 80 CHARACTERS
           DEPENDING ON WS-LEN.
       01  G-REC PIC X(80).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE 7 TO F-ZONED
           MOVE -5 TO F-LONG
           MOVE 1.5 TO F-FLOAT
           WRITE F-REC
           CLOSE F
           OPEN INPUT G
           READ G
           DISPLAY "[" G-REC(1:WS-LEN) "]"
           CLOSE G
           STOP RUN.
