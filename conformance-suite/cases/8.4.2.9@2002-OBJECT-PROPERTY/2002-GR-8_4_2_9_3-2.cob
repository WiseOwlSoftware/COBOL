      *>--- conformance-case
      *> id: 2002-GR-8_4_2_9_3-2
      *> rules: [2002-GR-8.4.2.9.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.9.3 GR2 (Object property). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite rule: never DISPLAY an unedited numeric item. SHOWVAL
      *> DISPLAYs W-VAL PIC 9(3) and W-CNT PIC 9; their device form is
      *> the implementor's (14.9.11.4 GR1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-VAL PIC 9(3) VALUE 0.
       01 W-CNT PIC 9 VALUE 0.
       01 E-VAL PIC ZZ9.
       01 E-CNT PIC Z9.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY Val.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P-IN PIC 9(2).
       PROCEDURE DIVISION USING P-IN.
           MOVE P-IN TO W-VAL
           ADD 1 TO W-CNT.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWVAL.
       PROCEDURE DIVISION.
           MOVE W-VAL TO E-VAL
           MOVE W-CNT TO E-CNT
           DISPLAY "VAL=" E-VAL " CNT=" E-CNT.
       END METHOD SHOWVAL.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY Val.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Counter.
       01 W-SRC PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
           INVOKE Counter "NEW" RETURNING OBJ
           MOVE W-SRC TO Val OF OBJ
           INVOKE OBJ "SHOWVAL"
           MOVE 45 TO Val OF OBJ
           INVOKE OBJ "SHOWVAL"
           STOP RUN.
       END PROGRAM MAINPROG.
