      *>--- conformance-case
      *> id: 2014-RV-15_29_2-2
      *> rules: [2014-RV-15.29.2-2, 2014-FMT-15.29.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.29.2 RV2 (EXCEPTION-STATEMENT function). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-USER CHECKING ON WITH LOCATION
       >>TURN EC-OVERFLOW-STRING CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ESLOWER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-DST PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           raise exception ec-user-lo.
           DISPLAY "[" FUNCTION EXCEPTION-STATEMENT "]".
           String "ABCDEFG" delimited by size into W-DST
               on overflow continue
           end-string.
           DISPLAY "[" FUNCTION EXCEPTION-STATEMENT "]".
           STOP RUN.
