      *>--- conformance-case
      *> id: 2014-FMT-11_2_1-2
      *> rules: [2014-FMT-11.2.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.2.1 (Identification division structure). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC X.
       
       PROCEDURE DIVISION.
           CONTINUE.
           DISPLAY "OK".
       END PROGRAM M1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       
       OBJECT.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       END OBJECT.
       END CLASS C1.
