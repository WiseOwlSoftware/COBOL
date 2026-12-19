      *>--- conformance-case
      *> id: SR-14_9_43_3-5
      *> rules: [SR-14.9.43.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.43.3 SR5 (STRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. STRTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-OUT   PIC X(6) VALUE ALL "*".
000600 01  WS-SRC   PIC X(4) VALUE "CD  ".
000700 PROCEDURE DIVISION.
000800     STRING "AB" DELIMITED BY SIZE
000900            WS-SRC DELIMITED BY SPACE
001000            INTO WS-OUT
001100     END-STRING
001200     DISPLAY WS-OUT
001300     STOP RUN.
