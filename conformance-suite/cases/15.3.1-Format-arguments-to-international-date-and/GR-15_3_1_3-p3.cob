      *>--- conformance-case
      *> id: GR-15_3_1_3-p3
      *> rules: [GR-15.3.1.3-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.3.1.3 (Format arguments to international date and time
      *> functions). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by
      *> inventory-2023 new-10 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAYOFMONTH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD" "20230131")
           DISPLAY "20230131 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD" "20230132")
           DISPLAY "20230132 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD" "20230100")
           DISPLAY "20230100 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD" "20230228")
           DISPLAY "20230228 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD" "20230229")
           DISPLAY "20230229 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD" "20240229")
           DISPLAY "20240229 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD" "20240230")
           DISPLAY "20240230 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD" "19000229")
           DISPLAY "19000229 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD" "20000229")
           DISPLAY "20000229 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD" "20230430")
           DISPLAY "20230430 " R
           COMPUTE R = FUNCTION TEST-FORMATTED-DATETIME(
               "YYYYMMDD" "20230431")
           DISPLAY "20230431 " R
           STOP RUN.
