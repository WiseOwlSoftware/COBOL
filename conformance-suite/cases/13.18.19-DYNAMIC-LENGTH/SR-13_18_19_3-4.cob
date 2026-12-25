      *>--- conformance-case
      *> id: SR-13_18_19_3-4
      *> rules: [SR-13.18.19.3-4, 2014-FMT-13.18.19.1,
      *>    2014-SR-13.18.19.2-4, FMT-13.16.2]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.19.3 SR4 (DYNAMIC LENGTH clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.19.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNLIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE MYSTRUCT IS SHORT PREFIXED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STR PIC X DYNAMIC LENGTH MYSTRUCT LIMIT IS 10.
       PROCEDURE DIVISION.
           MOVE "HELLO" TO WS-STR
           DISPLAY WS-STR
           STOP RUN.
