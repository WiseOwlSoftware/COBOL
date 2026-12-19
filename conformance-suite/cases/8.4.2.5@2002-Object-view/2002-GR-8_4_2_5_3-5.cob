      *>--- conformance-case
      *> id: 2002-GR-8_4_2_5_3-5
      *> rules: [2002-GR-8.4.2.5.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.5.3 GR5 (Object-view). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 8.4.2.5.1 format: identifier-1 AS [FACTORY OF] class-name-1
      *> [ONLY]; the test writes 'OBJ AS C FACTORY ONLY', a form the
      *> 2002 grammar does not define; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GETSELF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF.
       END METHOD GETSELF.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY HELLO".
       END METHOD HELLO.
       END FACTORY.
       END CLASS C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       01 FR USAGE OBJECT REFERENCE FACTORY OF C ONLY.
       PROCEDURE DIVISION.
           INVOKE C "GETSELF" RETURNING OBJ
           INVOKE OBJ AS FACTORY OF C ONLY "HELLO"
           SET FR TO OBJ AS FACTORY OF C ONLY
           INVOKE FR "HELLO"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
