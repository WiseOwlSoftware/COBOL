      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-6
      *> rules: [2002-GR-9.3.7.1.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.2 GR6 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: The suite's portability rules forbid DISPLAY of an
      *> unedited numeric item: DISPLAY N (PIC 9(3)) has an
      *> implementor-defined device form, so MOVE N to PIC X(3) and
      *> DISPLAY that; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IGETVAL.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
       END METHOD GETVAL.
       END INTERFACE IGETVAL.
       IDENTIFICATION DIVISION.
       CLASS-ID. CVAL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IGETVAL.
       IDENTIFICATION DIVISION.
       OBJECT.
           IMPLEMENTS IGETVAL.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
           MOVE 42 TO RES
           GOBACK.
       END METHOD GETVAL.
       END OBJECT.
       END CLASS CVAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CVAL
           INTERFACE IGETVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ1 USAGE OBJECT REFERENCE CVAL.
       01 OBJ USAGE OBJECT REFERENCE IGETVAL.
       01 N PIC 9(3) VALUE 0.
       01 N-X PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
           INVOKE CVAL "NEW" RETURNING OBJ1
           SET OBJ TO OBJ1
           INVOKE OBJ "GETVAL" RETURNING N
           MOVE N TO N-X
           DISPLAY N-X
           STOP RUN.
       END PROGRAM MAINP.
