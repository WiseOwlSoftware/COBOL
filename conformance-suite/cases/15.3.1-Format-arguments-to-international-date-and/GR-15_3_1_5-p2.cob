      *>--- conformance-case
      *> id: GR-15_3_1_5-p2
      *> rules: [GR-15.3.1.5-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.3.1.5 (Format arguments to international date and time
      *> functions). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by
      *> inventory-2023 new-10 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYOFYEAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYDDD" "2023000")
           DISPLAY "2023000 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYDDD" "2023001")
           DISPLAY "2023001 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYDDD" "2023365")
           DISPLAY "2023365 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYDDD" "2023366")
           DISPLAY "2023366 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYDDD" "2024366")
           DISPLAY "2024366 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYDDD" "2024367")
           DISPLAY "2024367 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYDDD" "1900366")
           DISPLAY "1900366 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYDDD" "2000366")
           DISPLAY "2000366 " R
           STOP RUN.
