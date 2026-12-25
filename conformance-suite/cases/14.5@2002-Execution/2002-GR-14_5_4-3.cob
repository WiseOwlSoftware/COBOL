      *>--- conformance-case
      *> id: 2002-GR-14_5_4-3
      *> rules: [2002-GR-14.5.4-3, 2014-SR-8.3.1.1.3.1-2,
      *>    2014-GR-14.6.4-3, 2014-GR-14.6.5-p2, 2014-GR-14.6.5-p1,
      *>    2002-SR-8.3.1.1.3.1-2, 2002-GR-14.5.5-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.4 GR3 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: DISPLAY X shows
      *> an unedited numeric item (PIC 9(4)), which the suite's
      *> portability rule forbids; per 14.9.11.4 GR1 its displayed form
      *> is the implementor's; by scripts/spec/place_witnesses.py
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
       01 R PIC X(4).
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
       01 X PIC X(4).
       PROCEDURE DIVISION.
           MOVE COUNTER :: "NEXTVAL" TO X
           DISPLAY X
           MOVE COUNTER :: "NEXTVAL" TO X
           DISPLAY X
           STOP RUN.
       END PROGRAM MAINPROG.
