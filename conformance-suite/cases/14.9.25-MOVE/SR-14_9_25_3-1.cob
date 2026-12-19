      *>--- conformance-case
      *> id: SR-14_9_25_3-1
      *> rules: [SR-14.9.25.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.25.3 SR1 (MOVE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVECLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC-A   PIC X(5) VALUE "HELLO".
       01 DST-A   PIC X(3).
       01 SRC-N   PIC 9(3) VALUE 42.
       01 DST-E   PIC ZZ9.
       01 DST-N   PIC 9(2).
       01 DST-W   PIC X(7).
       01  DST-N-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE SRC-A TO DST-A
           DISPLAY "[" DST-A "]"
           MOVE SRC-N TO DST-E
           DISPLAY "[" DST-E "]"
           MOVE SRC-N TO DST-N
           MOVE DST-N TO DST-N-E
           DISPLAY "[" DST-N-E "]"
           MOVE SRC-A TO DST-W
           DISPLAY "[" DST-W "]"
           STOP RUN.
