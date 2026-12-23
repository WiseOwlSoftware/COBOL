      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-10
      *> rules: [2002-GR-13.16.38.3-10, 2014-GR-13.18.40.3-10]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.3 GR10 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEDIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NE PIC NNBNN/N0.
       PROCEDURE DIVISION.
           MOVE N"ABCDE" TO WS-NE
           IF WS-NE = N"AB CD/E0"
               DISPLAY "AB CD/E0"
           ELSE
               DISPLAY "NOT AB CD/E0"
           END-IF
           STOP RUN.
