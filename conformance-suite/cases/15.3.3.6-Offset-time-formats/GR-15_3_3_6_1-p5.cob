      *>--- conformance-case
      *> id: GR-15_3_3_6_1-p5
      *> rules: [GR-15.3.3.6.1-p5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.3.3.6.1 (Offset time formats). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2023 new-10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZEROSIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss+hhmm" "12000000000")
           DISPLAY "12000000000 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss+hhmm" "120000+0000")
           DISPLAY "120000+0000 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss+hhmm" "12000000100")
           DISPLAY "12000000100 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss+hhmm" "12000000001")
           DISPLAY "12000000001 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss+hhmm" "12000010000")
           DISPLAY "12000010000 " R
           STOP RUN.
