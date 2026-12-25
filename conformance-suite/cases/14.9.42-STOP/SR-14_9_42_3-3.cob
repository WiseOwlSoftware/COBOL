      *>--- conformance-case
      *> id: SR-14_9_42_3-3
      *> rules: [SR-14.9.42.3-3, SR-8.10-T2.30, 2014-SR-14.9.38.2-3,
      *>    FMT-14.9.42.2, 2014-SR-8.10-T1.48]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.42.3 SR3 (STOP statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.42.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "BEFORE STOP " WS-N-E
           STOP RUN WITH NORMAL STATUS 0.
