      *>--- conformance-case
      *> id: SR-13_16_3-19
      *> rules: [SR-13.16.3-19, 2014-SR-13.16.2-19]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR19 (Data description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.16.3 SR19) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCNOSGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-AMT   PIC 9(3).99 LOCALE SIZE IS 12.
       01 WS-LEAD  PIC S9(3) SIGN IS LEADING SEPARATE.
       01  WS-LEAD-E PIC +999.
       PROCEDURE DIVISION.
           MOVE -12 TO WS-LEAD
           MOVE WS-LEAD TO WS-LEAD-E
           DISPLAY WS-LEAD-E
           DISPLAY "OK"
           STOP RUN.
