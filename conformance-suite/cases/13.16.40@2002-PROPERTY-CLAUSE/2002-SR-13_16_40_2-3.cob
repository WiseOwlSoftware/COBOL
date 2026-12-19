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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite rule: never DISPLAY an unedited numeric item. CNT is PIC
      *> 9(3) unedited, and DISPLAY CNT OF OBJ shows it directly; its
      *> device form is the implementor's (14.9.11.4 GR1); by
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
       01 ED PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE PCLASS "NEW" RETURNING OBJ
           MOVE CNT OF OBJ TO ED
           DISPLAY ED
           MOVE 42 TO CNT OF OBJ
           MOVE CNT OF OBJ TO ED
           DISPLAY ED
           STOP RUN.
       END PROGRAM PTEST.
