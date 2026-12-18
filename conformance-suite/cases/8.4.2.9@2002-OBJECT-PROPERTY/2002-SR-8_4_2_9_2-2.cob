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
      *> from the audit's draft, confirmed by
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
           CLASS CNTCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CNTCLS.
       01 WS-N PIC 9(3).
       PROCEDURE DIVISION.
           INVOKE CNTCLS "NEW" RETURNING OBJ
           MOVE PROPERTY CNT OF OBJ TO WS-N
           DISPLAY WS-N
           MOVE 7 TO PROPERTY CNT OF OBJ
           MOVE PROPERTY CNT OF OBJ TO WS-N
           DISPLAY WS-N
           STOP RUN.
       END PROGRAM MAINPROG.
