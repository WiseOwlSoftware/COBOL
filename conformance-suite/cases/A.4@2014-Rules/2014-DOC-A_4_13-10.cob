      *>--- conformance-case
      *> id: 2014-DOC-A_4_13-10
      *> rules: [2014-DOC-A.4.13-10]
      *> accept: [2014]
      *> requires: [2014-A.4.11, 2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:A.4.13 item 10 (?). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r3 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-VALIDATE CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. ECVCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           EXIT METHOD RAISING EXCEPTION EC-VALIDATE-RELATION.
       END METHOD M.
       END OBJECT.
       END CLASS ECVCLS.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ECVFUN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R
           EXIT FUNCTION RAISING EXCEPTION EC-VALIDATE-CONTENT.
       END FUNCTION ECVFUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECVMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ECVCLS
           FUNCTION ECVFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE ECVCLS.
       01 N PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE.
       P1.
           DISPLAY "  " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       M1.
           DISPLAY "RAISE"
           RAISE EXCEPTION EC-VALIDATE-CONTENT
           RAISE EXCEPTION EC-VALIDATE-FORMAT
           RAISE EXCEPTION EC-VALIDATE-RELATION
           DISPLAY "GOBACK"
           CALL "ECVGO"
           DISPLAY "EXIT PROGRAM"
           CALL "ECVEX"
           DISPLAY "EXIT FUNCTION"
           MOVE FUNCTION ECVFUN TO N
           DISPLAY "EXIT METHOD"
           INVOKE ECVCLS "NEW" RETURNING O
           INVOKE O "M"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM ECVMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECVGO.
       PROCEDURE DIVISION.
           GOBACK RAISING EXCEPTION EC-VALIDATE-CONTENT.
       END PROGRAM ECVGO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECVEX.
       PROCEDURE DIVISION.
           EXIT PROGRAM RAISING EXCEPTION EC-VALIDATE-FORMAT.
       END PROGRAM ECVEX.
