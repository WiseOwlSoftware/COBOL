      *>--- conformance-case
      *> id: SR-12_3_7_3-28
      *> rules: [SR-12.3.7.3-28]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.7.3 SR28 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:12.3.7.3 SR28) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURRTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT PIC #999.99 USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE 12.5 TO AMT
           DISPLAY AMT
           STOP RUN.
