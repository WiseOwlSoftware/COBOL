      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_124
      *> rules: [2014-GR-14.6.12.1.5-T14.124]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 124 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r33 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-STORAGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-STORAGE.
       D-P.
           DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           ALLOCATE 10 CHARACTERS RETURNING P1
           SET P2 TO P1
           FREE P1
           FREE P2
           DISPLAY "AFTER"
           STOP RUN.
