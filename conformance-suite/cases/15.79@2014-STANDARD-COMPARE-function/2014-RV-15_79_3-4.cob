      *>--- conformance-case
      *> id: 2014-RV-15_79_3-4
      *> rules: [2014-RV-15.79.3-4, 2014-FMT-15.79.1]
      *> accept: [2014]
      *> requires: [2014-A.3-19, 2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.79.3 RV4 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADJSC34.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE SPACES.
       01 C PIC X VALUE X"01".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SP=" FUNCTION STANDARD-COMPARE(S C 4)
           DISPLAY "TR=" FUNCTION STANDARD-COMPARE("a  " "a" 4)
           STOP RUN.
