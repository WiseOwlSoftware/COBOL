      *>--- conformance-case
      *> id: 2014-RV-15_24_2-4
      *> rules: [2014-RV-15.24.2-4, 2014-RV-15.6-T22.18]
      *> accept: [2014]
      *> requires: [2014-A.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.24.2 RV4 (E function). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E34.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC -9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE D = (FUNCTION E - 2.718281828459045235360287471)
               * 10 ** 33
           DISPLAY "LAST=" D
           STOP RUN.
