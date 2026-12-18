      *>--- conformance-case
      *> id: 2002-SR-13_16_40_2-2
      *> rules: [2002-SR-13.16.40.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.40.2 SR2 (PROPERTY clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 7 PROPERTY.
       END OBJECT.
       END CLASS PCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PCLS
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PCLS.
       01 W PIC 9(3).
       PROCEDURE DIVISION.
           INVOKE PCLS "New" RETURNING OBJ
           MOVE CNT OF OBJ TO W
           DISPLAY W
           MOVE 42 TO CNT OF OBJ
           MOVE CNT OF OBJ TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINP.
