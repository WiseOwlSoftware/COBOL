      *>--- conformance-case
      *> id: 2002-GR-9_3_14-p1
      *> rules: [2002-GR-9.3.14-p1, 2014-GR-11.1-p2, 2002-GR-11-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.3.14 p1 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Portability
      *> rules forbid DISPLAYing an unedited numeric item. DISPLAY V
      *> shows V PIC 9, whose device form is the implementor's
      *> (14.9.11.4 GR1). The expected 7 and 9 are otherwise right; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Cnt INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE N TO R
           EXIT METHOD.
       END METHOD GETN.
       IDENTIFICATION DIVISION.
       METHOD-ID. SETN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9.
       PROCEDURE DIVISION USING P.
           MOVE P TO N
           EXIT METHOD.
       END METHOD SETN.
       END OBJECT.
       END CLASS Cnt.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Cnt.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE Cnt.
       01 O2 USAGE OBJECT REFERENCE Cnt.
       01 V PIC 9 VALUE 0.
       01 D PIC X VALUE SPACE.
       PROCEDURE DIVISION.
           INVOKE Cnt "NEW" RETURNING O1
           MOVE 9 TO V
           INVOKE O1 "SETN" USING V
           INVOKE Cnt "NEW" RETURNING O2
           INVOKE O2 "GETN" RETURNING V
           MOVE V TO D
           DISPLAY D
           INVOKE O1 "GETN" RETURNING V
           MOVE V TO D
           DISPLAY D
           SET O1 TO NULL
           SET O2 TO NULL
           STOP RUN.
       END PROGRAM MAINP.
