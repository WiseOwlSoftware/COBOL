      *>--- conformance-case
      *> id: 2002-SR-8_4_2_9_2-2
      *> rules: [2002-SR-8.4.2.9.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.9.2 SR2 (Object property). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 8.4.2.9.1 format is 'property-name-1 OF identifier-1' with no
      *> PROPERTY keyword; SR1: property-name-1 shall be an object
      *> property specified in the REPOSITORY paragraph; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CNTCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 42 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS CNTCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNTCLS
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CNTCLS.
       01 WS-X PIC X(3).
       PROCEDURE DIVISION.
           INVOKE CNTCLS "NEW" RETURNING OBJ
           MOVE CNT OF OBJ TO WS-X
           DISPLAY WS-X
           MOVE 7 TO CNT OF OBJ
           MOVE CNT OF OBJ TO WS-X
           DISPLAY WS-X
           STOP RUN.
       END PROGRAM MAINPROG.
