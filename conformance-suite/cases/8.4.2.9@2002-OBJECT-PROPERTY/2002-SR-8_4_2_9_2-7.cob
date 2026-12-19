      *>--- conformance-case
      *> id: 2002-SR-8_4_2_9_2-7
      *> rules: [2002-SR-8.4.2.9.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.9.2 SR7 (Object property). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> program DISPLAYs N, an unedited PIC 9(3) item. The suite's
      *> portability rule forbids that because its device form is the
      *> implementor's. Move it to an edited item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-VAL PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-OUT PIC 9(3).
       PROCEDURE DIVISION RETURNING L-OUT.
           MOVE W-VAL TO L-OUT
           GOBACK.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-IN PIC 9(3).
       PROCEDURE DIVISION USING BY VALUE L-IN.
           MOVE L-IN TO W-VAL
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS PCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PCLS
           PROPERTY VAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PCLS.
       01 N-ED PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE PCLS "NEW" RETURNING OBJ
           MOVE 42 TO VAL OF OBJ
           MOVE VAL OF OBJ TO N-ED
           DISPLAY N-ED
           MOVE 7 TO VAL OF OBJ
           MOVE VAL OF OBJ TO N-ED
           DISPLAY N-ED
           STOP RUN.
       END PROGRAM PTEST.
