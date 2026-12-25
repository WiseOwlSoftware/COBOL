      *>--- conformance-case
      *> id: SR-6_2_3_2-1
      *> rules: [SR-6.2.3.2-1, SR-6.2.3.1-p1, GR-6.3.7.1-p2,
      *>    SR-6.3.7.1-p3, SR-6.3.7.3-p1, GR-6.2.3.1-T1.1,
      *>    2014-SR-6.2.2.1-1, GR-6.2.1-p1, 2014-SR-6.2.2-p1,
      *>    2014-SR-6.3.6.2-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR1 (Floating indicators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:6.2.3.2 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOATCMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           DISPLAY "A" *>DISPLAY "B"
           ADD 1 TO WS-N *>ADD 5 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
