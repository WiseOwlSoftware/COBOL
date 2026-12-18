      *>--- conformance-case
      *> id: 2002-GR-14-p3-legal
      *> rules: [2002-GR-14-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14 p3 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(2).
       PROCEDURE DIVISION RETURNING R.
       END METHOD GETVAL.
       END INTERFACE I1.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I1.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R
           EXIT METHOD.
       END METHOD GETVAL.
       END OBJECT.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1
           INTERFACE I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE I1.
       01 V PIC 9(2).
       PROCEDURE DIVISION.
           INVOKE C1 "NEW" RETURNING OBJ
           INVOKE OBJ "GETVAL" RETURNING V
           DISPLAY V
           STOP RUN.
       END PROGRAM MAIN.
