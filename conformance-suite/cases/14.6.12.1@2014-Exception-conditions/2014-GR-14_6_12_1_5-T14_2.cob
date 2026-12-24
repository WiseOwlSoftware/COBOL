      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_2
      *> rules: [2014-GR-14.6.12.1.5-T14.2]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 2 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r31 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> EC-ARGUMENT (level 2) enables and selects its level-3 name
      *> (2014 14.6.12.1.5 Table 14 rows 2 and 3).
       >>TURN EC-ARGUMENT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9 VALUE -1.
       01 R PIC S9V99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT.
       D1-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           COMPUTE R = FUNCTION SQRT (N)
           DISPLAY "DONE"
           STOP RUN.
