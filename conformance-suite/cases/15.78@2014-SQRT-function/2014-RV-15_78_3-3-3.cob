      *>--- conformance-case
      *> id: 2014-RV-15_78_3-3-3
      *> rules: [2014-RV-15.78.3-3]
      *> accept: [2014]
      *> requires: [2014-A.3-3, 2014-A.3-5, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.78.3 RV3 (SQRT function). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:15.78.3 RV3, §2014:11.9.9.2 GR4 d): under INTERMEDIATE
      *> ROUNDING IS PROHIBITED a root that needs rounding sets
      *> EC-SIZE-TRUNCATION; an exact root does not.
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SQPROH.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4)V99 VALUE 7.
       01 E PIC ZZZ9.99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-TRUNCATION.
       H-P.
           DISPLAY "RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "SQRT(6.25)".
           COMPUTE R = FUNCTION SQRT(6.25).
           MOVE R TO E.
           DISPLAY E.
           DISPLAY "SQRT(2)".
           COMPUTE R = FUNCTION SQRT(2).
           DISPLAY "DONE".
           STOP RUN.
