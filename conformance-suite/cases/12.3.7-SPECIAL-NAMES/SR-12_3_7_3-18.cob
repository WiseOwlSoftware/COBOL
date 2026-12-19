      *>--- conformance-case
      *> id: SR-12_3_7_3-18
      *> rules: [SR-12.3.7.3-18]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.7.3 SR18 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-AMT    PIC 99V99 VALUE 12.34.
       01  WS-ED     PIC $99.99.
       PROCEDURE DIVISION.
           MOVE WS-AMT TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
