      *>--- conformance-case
      *> id: GR-15_3_3_3-p1
      *> rules: [GR-15.3.3.3-p1, GR-15.3.3.6.2-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.3.3.3; §2023:15.3.3.6.2 (Common time formats). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2023 new-10
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HOURS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss" "000000")
           DISPLAY "000000 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss" "230000")
           DISPLAY "230000 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss" "240000")
           DISPLAY "240000 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss" "300000")
           DISPLAY "300000 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "hh:mm:ss" "24:00:00")
           DISPLAY "24:00:00 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmssZ" "240000Z")
           DISPLAY "240000Z " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "hhmmss+hhmm" "240000+0000")
           DISPLAY "240000+0000 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDDThhmmss" "20240229T240000")
           DISPLAY "20240229T240000 " R
           STOP RUN.
