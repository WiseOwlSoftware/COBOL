      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-1
      *> rules: [2014-SR-12.3.7.2-1, 2014-FMT-12.3.7.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.2 SR1 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021SUB IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM S021SUB.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S021IF.
       END INTERFACE S021IF.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021CTR INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 7 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS S021CTR.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S021FN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION S021FN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S021CTR
           CLASS S021CTR
           INTERFACE S021IF
           INTERFACE S021IF
           PROPERTY CNT
           PROPERTY CNT
           FUNCTION S021FN
           FUNCTION S021FN
           PROGRAM S021SUB
           PROGRAM S021SUB
           FUNCTION MAX INTRINSIC
           FUNCTION MAX INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE S021CTR.
       01 W PIC X(3).
       01 N PIC 9.
       PROCEDURE DIVISION.
           INVOKE S021CTR "NEW" RETURNING OBJ
           MOVE CNT OF OBJ TO W
           DISPLAY W
           DISPLAY FUNCTION S021FN
           CALL S021SUB
           MOVE MAX(3 5) TO N
           MOVE N TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM S021MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021SUB.
       PROCEDURE DIVISION.
           DISPLAY "SUB".
       END PROGRAM S021SUB.
