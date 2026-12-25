      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-1-2
      *> rules: [2002-GR-14.5.12.1.4-1, 2014-GR-14.6.12.1.4-1,
      *>    GR-14.6.13.1.5-1, GR-14.6.13.1.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.4 GR1 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       END FACTORY.
       OBJECT.
       END OBJECT.
       END CLASS EXCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-A USAGE OBJECT REFERENCE EXCLS GLOBAL.
       01 OBJ-B USAGE OBJECT REFERENCE EXCLS GLOBAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-SEC SECTION.
           USE AFTER EXCEPTION OBJECT EXCLS.
       EXC-PARA.
           IF EXCEPTION-OBJECT = OBJ-A
               DISPLAY "SAME AS RAISED"
           ELSE
               DISPLAY "NOT RAISED OBJECT"
           END-IF
           IF EXCEPTION-OBJECT NOT = OBJ-B
               DISPLAY "DIFFERS FROM OTHER"
           ELSE
               DISPLAY "EQUALS OTHER"
           END-IF.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           INVOKE EXCLS "NEW" RETURNING OBJ-A
           INVOKE EXCLS "NEW" RETURNING OBJ-B
           CALL "SUBP"
           DISPLAY "AFTER CALL"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION RAISING EXCLS.
       SUB-PARA.
           GOBACK RAISING OBJ-A.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
