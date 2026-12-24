      *>--- conformance-case
      *> id: 2014-GR-8_8_1_5_3-2
      *> rules: [2014-GR-8.8.1.5.3-2]
      *> accept: [2014]
      *> requires: [2014-A.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.1.5.3 GR2 (Standard-decimal arithmetic). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POWR.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9V9(30) VALUE 1.234567890123456789012345678901.
       01 I PIC 99.
       01 N1 PIC 999 VALUE 0.
       01 N2 PIC 999 VALUE 0.
       01 N3 PIC 999 VALUE 0.
       01 N4 PIC 999 VALUE 0.
       01 D4 PIC 999 VALUE 0.
       PROCEDURE DIVISION.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 50
             ADD .010101010101010101010101010101 TO X
             IF X ** 1 NOT = X ADD 1 TO N1 END-IF
             IF X ** 2 NOT = X * X ADD 1 TO N2 END-IF
             IF X ** 3 NOT = (X * X) * X ADD 1 TO N3 END-IF
             IF X ** 4 NOT = (X * X) * (X * X) ADD 1 TO N4 END-IF
             IF X ** 4 NOT = ((X * X) * X) * X ADD 1 TO D4 END-IF
           END-PERFORM
           DISPLAY N1 " " N2 " " N3 " " N4
           IF D4 > 0 DISPLAY "DISCRIMINATES" END-IF
           STOP RUN.
