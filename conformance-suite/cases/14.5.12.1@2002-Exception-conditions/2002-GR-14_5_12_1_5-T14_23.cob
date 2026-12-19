      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_23
      *> rules: [2002-GR-14.5.12.1.5-T14.23]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 23 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Condition (1) requires program text in columns 8 to
      *> 72; '>>TURN' starts in column 7, the indicator area, so the
      *> directive is not valid fixed-form text and the test is not
      *> right as written; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOWUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC 9 VALUE 5.
       01 Z PIC 9 VALUE 0.
       01 X PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-PARA.
           DISPLAY "IN USE".
           COMPUTE X = Y / Z.
           DISPLAY "END USE".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE".
           COMPUTE X = Y / Z.
           DISPLAY "AFTER".
           STOP RUN.
