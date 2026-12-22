      *>--- conformance-case
      *> id: 2002-GR-9_3_12-p4-2
      *> rules: [2002-GR-9.3.12-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.12 p4 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w1 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Elem.
       END CLASS Elem.
       IDENTIFICATION DIVISION.
       CLASS-ID. Box USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Bump.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(4).
       PROCEDURE DIVISION RETURNING RES.
           ADD 1 TO CNT
           MOVE CNT TO RES
           EXIT METHOD.
       END METHOD Bump.
       END FACTORY.
       END CLASS Box.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Elem
           CLASS Box
           CLASS IntBox AS "IntBox" EXPANDS Box USING Elem.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           INVOKE IntBox "Bump" RETURNING N
           DISPLAY "MAINP " N
           CALL "SECOND"
           INVOKE IntBox "Bump" RETURNING N
           DISPLAY "MAINP " N
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECOND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Elem
           CLASS Box
           CLASS IntBox AS "IntBox" EXPANDS Box USING Elem.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           INVOKE IntBox "Bump" RETURNING N
           DISPLAY "SECOND " N
           EXIT PROGRAM.
       END PROGRAM SECOND.
