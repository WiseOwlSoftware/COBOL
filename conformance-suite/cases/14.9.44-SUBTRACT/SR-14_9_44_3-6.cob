      *>--- conformance-case
      *> id: SR-14_9_44_3-6
      *> rules: [SR-14.9.44.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.44.3 SR6 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  A    PIC 99 VALUE 3.
           05  B    PIC 99 VALUE 4.
           05  C    PIC 99 VALUE 5.
       01  G2.
           05  A    PIC 99 VALUE 10.
           05  B    PIC 99 VALUE 20.
           05  D    PIC 99 VALUE 30.
       PROCEDURE DIVISION.
           SUBTRACT CORRESPONDING G1 FROM G2.
           DISPLAY A OF G2.
           DISPLAY B OF G2.
           DISPLAY D OF G2.
           DISPLAY C OF G1.
           STOP RUN.
