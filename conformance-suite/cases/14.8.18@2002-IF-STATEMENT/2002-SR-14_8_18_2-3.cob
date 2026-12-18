      *>--- conformance-case
      *> id: 2002-SR-14_8_18_2-3
      *> rules: [2002-SR-14.8.18.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.18.2 SR3 (IF statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ELSENS.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-A PIC 9 VALUE 2.
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     IF WS-A = 1
000900         DISPLAY "ONE".
001000     DISPLAY "AFTER-FALSE".
001100     IF WS-A = 2
001200         DISPLAY "TWO".
001300     DISPLAY "AFTER-TRUE".
001400     IF WS-A = 3
001500         NEXT SENTENCE.
001600     DISPLAY "AFTER-NS".
001700     STOP RUN.
