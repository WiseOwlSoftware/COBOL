      *>--- conformance-case
      *> id: RV-15_4-p1
      *> rules: [RV-15.4-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.4 (Intrinsic functions). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2023 new-10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RVMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       D-P.
           DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           MOVE FUNCTION BOOLEAN-OF-INTEGER(5, 1073741792) TO B
           DISPLAY "END"
           STOP RUN.
