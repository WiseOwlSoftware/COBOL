      *>--- conformance-case
      *> id: 2014-GR-12_4_4_3-6
      *> rules: [2014-GR-12.4.4.3-6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.3 GR6 (File control entry). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G6BPCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS REVN.
       SPECIAL-NAMES.
           ALPHABET REVN FOR NATIONAL IS N"C" N"B" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g6bpcs.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS A.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X.
          05 A PIC N.
       WORKING-STORAGE SECTION.
       01 W PIC N VALUE N"C".
       PROCEDURE DIVISION.
       MAIN-P.
           IF W < N"A"
               DISPLAY "PROGRAM REVERSED"
           ELSE
               DISPLAY "PROGRAM NATIVE"
           END-IF
           OPEN OUTPUT F
           MOVE "1" TO K
           MOVE N"C" TO A
           WRITE R
           MOVE "2" TO K
           MOVE N"A" TO A
           WRITE R
           MOVE "3" TO K
           MOVE N"B" TO A
           WRITE R
           CLOSE F
           OPEN INPUT F
           MOVE N"A" TO A
           START F KEY IS NOT LESS THAN A
           PERFORM 3 TIMES
               READ F NEXT
               DISPLAY K
           END-PERFORM
           CLOSE F
           STOP RUN.
