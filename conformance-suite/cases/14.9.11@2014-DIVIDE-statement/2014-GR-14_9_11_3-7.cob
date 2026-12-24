      *>--- conformance-case
      *> id: 2014-GR-14_9_11_3-7
      *> rules: [2014-GR-14.9.11.3-7, 2014-SR-14.9.11.2-4]
      *> accept: [2014]
      *> requires: [2014-A.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.11.3 GR7 (DIVIDE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DR.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9(31) VALUE 1234567890123456789012345678901.
       01 D PIC 9V9(30) VALUE 3.000000000000000000000000000001.
       01 T PIC 9(31).
       01 R PIC S9V9(30) SIGN IS LEADING SEPARATE.
       01 E PIC +9.99E+99.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE V BY D GIVING T REMAINDER R
              ON SIZE ERROR DISPLAY "SIZE ERROR"
           END-DIVIDE
           DISPLAY "T " T
           DISPLAY "R " R
           STOP RUN.
