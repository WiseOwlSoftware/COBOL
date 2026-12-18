      *>--- conformance-case
      *> id: 2002-GR-9_3_14-p1
      *> rules: [2002-GR-9.3.14-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.14 p1 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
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
       METHOD-ID. GetN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE N TO R
           EXIT METHOD.
       END METHOD GetN.
       IDENTIFICATION DIVISION.
       METHOD-ID. SetN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9.
       PROCEDURE DIVISION USING P.
           MOVE P TO N
           EXIT METHOD.
       END METHOD SetN.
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
       01 V PIC 9.
       PROCEDURE DIVISION.
           INVOKE Cnt "New" RETURNING O1
           MOVE 9 TO V
           INVOKE O1 "SetN" USING V
           INVOKE Cnt "New" RETURNING O2
           INVOKE O2 "GetN" RETURNING V
           DISPLAY V
           INVOKE O1 "GetN" RETURNING V
           DISPLAY V
           SET O1 TO NULL
           SET O2 TO NULL
           STOP RUN.
       END PROGRAM MAINP.
