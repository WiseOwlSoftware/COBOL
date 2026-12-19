      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-5-legal
      *> rules: [2002-SR-14.8.24.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR5 (MOVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MVSPACE.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC X(5) VALUE "ABCDE".
000600 01 WS-N PIC 9(3) VALUE 123.
000700 01 WS-E PIC ZZ9.
       01  WS-N-E PIC ZZ9.
000800 PROCEDURE DIVISION.
000900     MOVE SPACE TO WS-A
001000     DISPLAY "[" WS-A "]"
001100     MOVE ZERO TO WS-N
           MOVE WS-N TO WS-N-E
001200     DISPLAY "[" WS-N-E "]"
001300     MOVE ZERO TO WS-E
001400     DISPLAY "[" WS-E "]"
001500     STOP RUN.
