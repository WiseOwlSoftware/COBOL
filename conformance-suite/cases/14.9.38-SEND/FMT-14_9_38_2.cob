      *>--- conformance-case
      *> id: FMT-14_9_38_2
      *> rules: [FMT-14.9.38.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.38.2 (SEND statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SENDFMT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-FLAG PIC 9 VALUE 0.
000600 01 WS-MSG PIC X(10) VALUE "HELLO".
000700 01 WS-TAG USAGE MESSAGE-TAG.
000800 PROCEDURE DIVISION.
000900     IF WS-FLAG = 1
001000         SEND "SERVER1" FROM WS-MSG RETURNING WS-TAG
001100             NOT ON EXCEPTION DISPLAY "SENT"
001200             ON EXCEPTION DISPLAY "FAILED"
001300         END-SEND
001400         DISPLAY "NOT REACHED"
001500     ELSE
001600         DISPLAY "ELSE TAKEN"
001700     END-IF
001800     DISPLAY "DONE"
001900     STOP RUN.
