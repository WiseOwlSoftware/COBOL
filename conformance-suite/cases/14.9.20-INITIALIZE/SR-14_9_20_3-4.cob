      *>--- conformance-case
      *> id: SR-14_9_20_3-4
      *> rules: [SR-14.9.20.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.3 SR4 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A    PIC X(3).
           05  N    PIC 9(2).
           05  B    PIC X(2).
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE "ZZZ" TO A
           MOVE 99 TO N
           MOVE "QQ" TO B
           INITIALIZE G REPLACING ALPHANUMERIC DATA BY "AB"
                                  NUMERIC DATA BY 7
           MOVE N TO N-E
           DISPLAY "[" A "|" N-E "|" B "]"
           STOP RUN.
