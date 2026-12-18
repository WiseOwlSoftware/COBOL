      *>--- conformance-case
      *> id: 2002-SR-13_16_40_2-3
      *> rules: [2002-SR-13.16.40.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.40.2 SR3 (PROPERTY clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PCLASS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 7 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PCLASS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PCLASS
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PCLASS.
       PROCEDURE DIVISION.
           INVOKE PCLASS "NEW" RETURNING OBJ
           DISPLAY CNT OF OBJ
           MOVE 42 TO CNT OF OBJ
           DISPLAY CNT OF OBJ
           STOP RUN.
       END PROGRAM PTEST.
