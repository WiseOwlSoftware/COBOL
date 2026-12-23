      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_1_3_3-p1
      *> rules: [2014-GR-8.8.1.3.1.3.3-p1, 2014-SR-8.10-T1.32,
      *>    2014-SR-8.10-T1.54, 2014-SR-8.10-T1.59, 2014-GR-11.9.9.2-2,
      *>    2014-GR-14.7.4-9]
      *> accept: [2014]
      *> requires: [A.3-10, arithmetic-standard-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.1.3.1.3.3 p1 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r1 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STPRO.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V9(5) VALUE 4.
       01 E PIC 9.9(5).
       PROCEDURE DIVISION.
           COMPUTE R = 2 / 3
               ON SIZE ERROR DISPLAY "DIV=" FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "DIV=NOSE"
           END-COMPUTE
           MOVE R TO E
           DISPLAY "R=" E
           COMPUTE R = 2 / 4
               ON SIZE ERROR DISPLAY "EXACT=" FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR
                   MOVE R TO E
                   DISPLAY "EXACT=" E
           END-COMPUTE
           COMPUTE R = 1.0E+32 + 1 - 1.0E+32
               ON SIZE ERROR DISPLAY "ADD=" FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "ADD=NOSE"
           END-COMPUTE
           STOP RUN.
