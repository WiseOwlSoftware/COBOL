      *>--- conformance-case
      *> id: 2002-GR-6_2_4-p9
      *> rules: [2002-GR-6.2.4-p9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.4 p9 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(3)                                            VALUE
       'ABC'.
       PROCEDURE DIVISION.
           DISPLAY WS-X.
           STOP RUN.
