      *>--- conformance-case
      *> id: 2014-GR-7_3_18_3-1-3
      *> rules: [2014-GR-7.3.18.3-1, GR-7.3.21.4-1,
      *>    2002-GR-7.2.17.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The same rules at the other editions: 2002 7.2.17.3, 2023
      *> 7.3.21.4.
      *> §2014:7.3.18.3 GR1 (PROPAGATE directive). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PRFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       01 I PIC 99 VALUE 7.
       LINKAGE SECTION.
       01 RV PIC 9.
       PROCEDURE DIVISION RETURNING RV.
           MOVE "1" TO E(I).
           DISPLAY "F CONTINUED".
           MOVE 1 TO RV.
           GOBACK.
       END FUNCTION PRFF.
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PRFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
           DISPLAY "M CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
           COMPUTE R = FUNCTION PRFF().
           DISPLAY "M AFTER F".
           STOP RUN.
       END PROGRAM PRFM.
