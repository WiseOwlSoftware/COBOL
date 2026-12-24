      *>--- conformance-case
      *> id: 2014-RV-15_78_3-3-2
      *> rules: [2014-RV-15.78.3-3]
      *> accept: [2014]
      *> requires: [2014-A.3-3, 2014-A.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.78.3 RV3 (SQRT function). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:15.78.3 RV3: SQRT(10) rounded to 34 digits by the
      *> INTERMEDIATE ROUNDING in effect (§2014:11.9.9.2 GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SQ3b.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9(3).
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE D =
               (FUNCTION SQRT(10) - 3
                - 0.162277660168379331998893544432)
               * 1000000000000000000 * 1000000000000000.
           MOVE D TO E.
           DISPLAY "TAIL=" E.
           STOP RUN.
