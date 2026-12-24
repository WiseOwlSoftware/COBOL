      *>--- conformance-case
      *> id: 2014-RV-15_68_2-2
      *> rules: [2014-RV-15.68.2-2, 2014-RV-15.4.1-p3]
      *> accept: [2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.68.2 RV2 (PI function). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PISTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC -9V9(8).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE D = (FUNCTION PI - 3.14159265358979323846264338327)
               * 10 ** 29
           DISPLAY "PI " D
           STOP RUN.
