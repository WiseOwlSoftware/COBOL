      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-4
      *> rules: [2002-GR-9.3.7.1.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1.2 GR4 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION RETURNING R.
       END METHOD GETV.
       END INTERFACE IFACE.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IFACE.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IFACE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R
           EXIT METHOD.
       END METHOD GETV.
       END OBJECT.
       END CLASS CLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLS
           INTERFACE IFACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE IFACE.
       01 V PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
           INVOKE CLS "NEW" RETURNING OBJ
           INVOKE OBJ "GETV" RETURNING V
           DISPLAY V
           STOP RUN.
       END PROGRAM MAINP.
