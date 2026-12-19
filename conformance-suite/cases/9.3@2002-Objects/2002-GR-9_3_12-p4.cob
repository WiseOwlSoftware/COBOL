      *>--- conformance-case
      *> id: 2002-GR-9_3_12-p4
      *> rules: [2002-GR-9.3.12-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.12 p4 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Same
      *> externalized class-name + same parameterized class + same
      *> actual parameters "are the same class instance": one factory,
      *> so the count is shared. But DISPLAY N shows an unedited
      *> numeric; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Elem INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS Elem.

       IDENTIFICATION DIVISION.
       CLASS-ID. Box INHERITS BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Bump AS "Bump".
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
           CLASS IntBoxA AS "IntBox" EXPANDS Box USING Elem.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       01 NE PIC Z(3)9.
       PROCEDURE DIVISION.
           INVOKE IntBoxA "Bump" RETURNING N
           MOVE N TO NE
           DISPLAY "A " NE
           CALL "SUBP"
           INVOKE IntBoxA "Bump" RETURNING N
           MOVE N TO NE
           DISPLAY "A " NE
           STOP RUN.
       END PROGRAM MAINP.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Elem
           CLASS Box
           CLASS IntBoxB AS "IntBox" EXPANDS Box USING Elem.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       01 NE PIC Z(3)9.
       PROCEDURE DIVISION.
           INVOKE IntBoxB "Bump" RETURNING N
           MOVE N TO NE
           DISPLAY "B " NE
           GOBACK.
       END PROGRAM SUBP.
