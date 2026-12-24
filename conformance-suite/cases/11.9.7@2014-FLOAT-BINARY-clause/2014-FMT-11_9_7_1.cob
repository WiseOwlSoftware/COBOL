      *>--- conformance-case
      *> id: 2014-FMT-11_9_7_1
      *> rules: [2014-FMT-11.9.7.1]
      *> accept: [2014]
      *> requires: [2014-A.3-6, 2014-A.3-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.9.7.1 (FLOAT-BINARY clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFFB.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "RFFBA"
           CALL "RFFBB"
           CALL "RFFBC"
           STOP RUN.
       END PROGRAM RFFB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFFBA.
       OPTIONS.
           FLOAT-BINARY HIGH-ORDER-RIGHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 F USAGE FLOAT-BINARY-32 VALUE 1.5.
       01 X REDEFINES G PIC X(4).
       01 N1 PIC ZZ9.
       01 N4 PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION ORD(X(1:1)) TO N1
           MOVE FUNCTION ORD(X(4:1)) TO N4
           DISPLAY "A " N1 " " N4
           GOBACK.
       END PROGRAM RFFBA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFFBB.
       OPTIONS.
           FLOAT-BINARY DEFAULT HIGH-ORDER-RIGHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 F USAGE FLOAT-BINARY-32 VALUE 1.5.
       01 X REDEFINES G PIC X(4).
       01 N1 PIC ZZ9.
       01 N4 PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION ORD(X(1:1)) TO N1
           MOVE FUNCTION ORD(X(4:1)) TO N4
           DISPLAY "B " N1 " " N4
           GOBACK.
       END PROGRAM RFFBB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RFFBC.
       OPTIONS.
           FLOAT-BINARY IS HIGH-ORDER-LEFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 F USAGE FLOAT-BINARY-32 VALUE 1.5.
       01 X REDEFINES G PIC X(4).
       01 N1 PIC ZZ9.
       01 N4 PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION ORD(X(1:1)) TO N1
           MOVE FUNCTION ORD(X(4:1)) TO N4
           DISPLAY "C " N1 " " N4
           GOBACK.
       END PROGRAM RFFBC.
