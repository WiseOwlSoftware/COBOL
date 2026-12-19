      *>--- conformance-case
      *> id: 2002-GR-9_3_14_1-p2
      *> rules: [2002-GR-9.3.14.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.14.1 p2 (Object life cycle). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Factory object 'destroyed after it is last referenced by a run
      *> unit', so CNT persists across INVOKEs: 001,002,003. But DISPLAY
      *> V shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO CNT
           MOVE CNT TO R
           GOBACK.
       END METHOD BUMP.
       END FACTORY.
       END CLASS COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9(3) VALUE 0.
       01 D PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
           INVOKE COUNTER "BUMP" RETURNING V
           MOVE V TO D
           DISPLAY D
           INVOKE COUNTER "BUMP" RETURNING V
           MOVE V TO D
           DISPLAY D
           INVOKE COUNTER "BUMP" RETURNING V
           MOVE V TO D
           DISPLAY D
           STOP RUN.
       END PROGRAM MAINP.
