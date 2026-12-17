      *>--- conformance-case
      *> id: 2002-SR-13_16_47_2-1
      *> rules: [2002-SR-13.16.47.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR1 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  X       PIC X(5).
       01  G2.
           05  X       PIC X(3).
       01  W           SAME AS X OF G1.
       PROCEDURE DIVISION.
           MOVE "ABCDEFG" TO W
           DISPLAY W
           STOP RUN.
