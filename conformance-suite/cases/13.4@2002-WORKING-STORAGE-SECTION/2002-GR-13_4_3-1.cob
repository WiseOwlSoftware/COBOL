      *>--- conformance-case
      *> id: 2002-GR-13_4_3-1
      *> rules: [2002-GR-13.4.3-1, 2014-GR-13.5.3-1, 2014-SR-13.5.2-1,
      *>    SR-13.5.3-1, 2002-SR-13.4.2-1, GR-13.5.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.4.3 GR1 (Working-storage section). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNCOUNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
           ADD 1 TO CNT
           MOVE CNT TO RES
           GOBACK.
       END FUNCTION FNCOUNT.
       IDENTIFICATION DIVISION.
       CLASS-ID. CTR INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FCNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. FBUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO FCNT
           MOVE FCNT TO R
           GOBACK.
       END METHOD FBUMP.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OCNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. OBUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO OCNT
           MOVE OCNT TO R
           GOBACK.
       END METHOD OBUMP.
       END OBJECT.
       END CLASS CTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNCOUNT
           CLASS CTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CTR.
       01 V PIC 9.
       01 W PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION FNCOUNT TO V
           MOVE V TO W
           DISPLAY "FN " W
           MOVE FUNCTION FNCOUNT TO V
           MOVE V TO W
           DISPLAY "FN " W
           MOVE FUNCTION FNCOUNT TO V
           MOVE V TO W
           DISPLAY "FN " W
           INVOKE CTR "FBUMP" RETURNING V
           MOVE V TO W
           DISPLAY "FACTORY " W
           INVOKE CTR "FBUMP" RETURNING V
           MOVE V TO W
           DISPLAY "FACTORY " W
           INVOKE CTR "NEW" RETURNING OBJ
           INVOKE OBJ "OBUMP" RETURNING V
           MOVE V TO W
           DISPLAY "OBJECT " W
           INVOKE OBJ "OBUMP" RETURNING V
           MOVE V TO W
           DISPLAY "OBJECT " W
           STOP RUN.
       END PROGRAM MAINP.
