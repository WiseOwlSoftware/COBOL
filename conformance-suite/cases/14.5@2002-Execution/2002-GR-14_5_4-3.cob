      *>--- conformance-case
      *> id: 2002-GR-14_5_4-3
      *> rules: [2002-GR-14.5.4-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.4 GR3 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * Expect: MOVE COUNTER :: "NEXTVAL" runs the method each time.
      * Its RETURNING value becomes the value used by the MOVE.
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. NEXTVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO CNT
           MOVE CNT TO R
           EXIT METHOD.
       END METHOD NEXTVAL.
       END FACTORY.
       END CLASS COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4).
       PROCEDURE DIVISION.
           MOVE COUNTER :: "NEXTVAL" TO X
           DISPLAY X
           MOVE COUNTER :: "NEXTVAL" TO X
           DISPLAY X
           STOP RUN.
       END PROGRAM MAINPROG.
