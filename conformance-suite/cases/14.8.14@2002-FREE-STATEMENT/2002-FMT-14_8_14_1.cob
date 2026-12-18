      *>--- conformance-case
      *> id: 2002-FMT-14_8_14_1
      *> rules: [2002-FMT-14.8.14.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.14.1 (FREE statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FREETEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 P1 USAGE POINTER.
000600 01 P2 USAGE POINTER.
000700 PROCEDURE DIVISION.
000800     ALLOCATE 8 CHARACTERS RETURNING P1
000900     ALLOCATE 16 CHARACTERS RETURNING P2
001000     FREE P1 P2
001100     IF P1 = NULL
001200         DISPLAY "P1 NULL"
001300     ELSE
001400         DISPLAY "P1 NOT NULL"
001500     END-IF
001600     IF P2 = NULL
001700         DISPLAY "P2 NULL"
001800     ELSE
001900         DISPLAY "P2 NOT NULL"
002000     END-IF
002100     STOP RUN.
