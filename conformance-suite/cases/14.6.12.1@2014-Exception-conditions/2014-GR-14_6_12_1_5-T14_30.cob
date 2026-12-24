      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_30
      *> rules: [2014-GR-14.6.12.1.5-T14.30]
      *> accept: [2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 30 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r2 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. NOSUCHF IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION NOSUCHF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECFN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION NOSUCHF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION.
       H-P.
           DISPLAY "DECL " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
       END DECLARATIVES.
       MAIN SECTION.
       M.
           DISPLAY "START".
           MOVE FUNCTION NOSUCHF TO Y.
           DISPLAY "AFTER".
           STOP RUN.
