      *>--- conformance-case
      *> id: SR-14_9_43_3-8
      *> rules: [SR-14.9.43.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.43.3 SR8 (STRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. STRNUM.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 N1 PIC 9(3) USAGE DISPLAY VALUE 42.
000600 01 N2 PIC 9(4) USAGE DISPLAY VALUE 1203.
000700 01 Z1 PIC 9 USAGE DISPLAY VALUE 0.
000800 01 R1 PIC X(10) VALUE SPACES.
000900 01 R2 PIC X(10) VALUE SPACES.
001000 PROCEDURE DIVISION.
001100     STRING N1 DELIMITED BY SIZE
001200            "/" DELIMITED BY SIZE
001300            N1 DELIMITED BY SIZE
001400            INTO R1
001500     END-STRING
001600     DISPLAY "[" R1 "]"
001700     STRING N2 DELIMITED BY Z1
001800            "X" DELIMITED BY SIZE
001900            INTO R2
002000     END-STRING
002100     DISPLAY "[" R2 "]"
002200     STOP RUN.
