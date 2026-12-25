      *>--- conformance-case
      *> id: 2002-GR-16_1_1_1-1
      *> rules: [2002-GR-16.1.1.1-1, 2014-GR-16.2.1.1-1, GR-16.2.1.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:16.1.1.1 GR1 (New method). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: New
      *> method ... initializes its instance data in accordance with
      *> 14.5.2.2 ... and returns a reference to the created object. But
      *> DISPLAY CNT shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 7.
       01 CNT-X PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BUMP.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           MOVE CNT TO CNT-X
           DISPLAY CNT-X.
       END METHOD BUMP.
       END OBJECT.
       END CLASS COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE COUNTER.
       01 O2 USAGE OBJECT REFERENCE COUNTER.
       PROCEDURE DIVISION.
           INVOKE COUNTER "New" RETURNING O1
           INVOKE O1 "BUMP"
           INVOKE O1 "BUMP"
           INVOKE COUNTER "New" RETURNING O2
           INVOKE O2 "BUMP"
           IF O1 = O2
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
       END PROGRAM MAINPG.
