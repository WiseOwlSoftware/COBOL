      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-p4
      *> rules: [2002-SR-13.16.38.5-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 p4 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPEDIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FP-ED   PIC +9.9E+99.
       PROCEDURE DIVISION.
           MOVE 1.5 TO FP-ED
           DISPLAY FP-ED
           MOVE -25 TO FP-ED
           DISPLAY FP-ED
           STOP RUN.
