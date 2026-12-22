      *>--- conformance-case
      *> id: SR-13_18_49_3-10
      *> rules: [SR-13.18.49.3-10, 2014-SR-13.18.49.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.49.3 SR10 (SAME AS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.49.4 GR2a) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A.
          05 A1 PIC X(3).
          05 A2 PIC 9(2).
       01 WS-B SAME AS WS-A.
       PROCEDURE DIVISION.
           MOVE "ABC" TO A1 OF WS-A
           MOVE 42 TO A2 OF WS-A
           MOVE "XYZ" TO A1 OF WS-B
           MOVE 7 TO A2 OF WS-B
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
