      *>--- conformance-case
      *> id: SR-13_18_49_3-4
      *> rules: [SR-13.18.49.3-4, 2014-SR-13.18.49.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.49.3 SR4 (SAME AS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.49.4 GR2a) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-AMT TYPEDEF PIC 9(2).
       01 SRC.
          05 A PIC X(3).
          05 B TYPE T-AMT.
       01 DST.
          05 C SAME AS SRC.
       PROCEDURE DIVISION.
           MOVE "XYZ" TO A OF C
           MOVE 7 TO B OF C
           MOVE "ABC" TO A OF SRC
           MOVE 42 TO B OF SRC
           DISPLAY A OF C
           DISPLAY B OF C
           DISPLAY DST
           DISPLAY SRC
           STOP RUN.
