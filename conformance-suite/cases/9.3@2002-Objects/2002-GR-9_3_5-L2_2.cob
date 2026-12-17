      *>--- conformance-case
      *> id: 2002-GR-9_3_5-L2_2
      *> rules: [2002-GR-9.3.5-L2.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.5 GRL2.2 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS-A INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "M IN CLS-A".
       END METHOD M.
       END OBJECT.
       END CLASS CLS-A.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS-B INHERITS CLS-A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLS-A.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. P.
       PROCEDURE DIVISION.
           DISPLAY "P IN CLS-B".
       END METHOD P.
       END OBJECT.
       END CLASS CLS-B.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS-C INHERITS CLS-B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLS-B.
       END CLASS CLS-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLS-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CLS-C.
       PROCEDURE DIVISION.
           INVOKE CLS-C "NEW" RETURNING OBJ
           INVOKE OBJ "M"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
