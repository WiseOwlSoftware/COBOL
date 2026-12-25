      *>--- conformance-case
      *> id: 2002-GR-14_8_45_3-14
      *> rules: [2002-GR-14.8.45.3-14, 2014-SR-8.4.2.6.2-2,
      *>    SR-8.4.3.6.3-2, 2002-SR-8.4.2.6.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.45.3 GR14 (USE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXOBJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE MYEXC.
       01 VAL PIC X(5) VALUE "HELLO".
       01 RES PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-SEC SECTION.
           USE AFTER EXCEPTION OBJECT MYEXC.
       EXC-PARA.
           IF EXCEPTION-OBJECT = OBJ
               DISPLAY "SAME OBJECT"
           ELSE
               DISPLAY "OTHER OBJECT"
           END-IF
           INVOKE EXCEPTION-OBJECT "GET-VAL" RETURNING RES
           DISPLAY RES
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           INVOKE MYEXC "NEW" RETURNING OBJ
           INVOKE OBJ "SET-VAL" USING VAL
           RAISE OBJ
           DISPLAY "NOT HANDLED"
           STOP RUN.
       END PROGRAM EXOBJ.
       IDENTIFICATION DIVISION.
       CLASS-ID. MYEXC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET-VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC X(5).
       PROCEDURE DIVISION USING V.
           MOVE V TO MSG.
       END METHOD SET-VAL.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET-VAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE MSG TO R.
       END METHOD GET-VAL.
       END OBJECT.
       END CLASS MYEXC.
