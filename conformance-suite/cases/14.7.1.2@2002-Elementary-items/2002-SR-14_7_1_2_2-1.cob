      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_2-1
      *> rules: [2002-SR-14.7.1.2.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1.2.2 SR1 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the test must never DISPLAY an unedited
      *> numeric item. DISPLAY "VAL=" N shows N PIC 9, whose device form
      *> 14.9.11.4 GR1 leaves to the implementor; by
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
       01 VAL PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DoWork.
       PROCEDURE DIVISION.
           MOVE 5 TO VAL
           INVOKE SELF "ShowIt" USING SELF
           EXIT METHOD.
       END METHOD DoWork.
       IDENTIFICATION DIVISION.
       METHOD-ID. ShowIt.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9.
       01 N-ED PIC Z.
       LINKAGE SECTION.
       01 OTHER-OBJ USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING OTHER-OBJ.
           INVOKE OTHER-OBJ "GetVal" RETURNING N
           MOVE N TO N-ED
           DISPLAY "VAL=" N-ED
           IF OTHER-OBJ = SELF
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           EXIT METHOD.
       END METHOD ShowIt.
       IDENTIFICATION DIVISION.
       METHOD-ID. GetVal.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE VAL TO R
           EXIT METHOD.
       END METHOD GetVal.
       END OBJECT.
       END CLASS Cnt.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Cnt.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Cnt.
       PROCEDURE DIVISION.
           INVOKE Cnt "New" RETURNING OBJ
           INVOKE OBJ "DoWork"
           STOP RUN.
       END PROGRAM MAINPROG.
