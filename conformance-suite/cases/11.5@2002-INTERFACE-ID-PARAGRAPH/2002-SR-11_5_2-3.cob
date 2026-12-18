      *>--- conformance-case
      *> id: 2002-SR-11_5_2-3
      *> rules: [2002-SR-11.5.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.5.2 SR3 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * Interface IBASE: declares the method GETVAL.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IBASE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
       END METHOD GETVAL.
       END INTERFACE IBASE.
      * Interface IDERIV inherits IBASE (IBASE does not inherit IDERIV).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IDERIV INHERITS IBASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IBASE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETTWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
       END METHOD GETTWO.
       END INTERFACE IDERIV.
      * Class CIMPL: its objects implement IDERIV.
       IDENTIFICATION DIVISION.
       CLASS-ID. CIMPL INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IDERIV.
       IDENTIFICATION DIVISION.
       OBJECT IMPLEMENTS IDERIV.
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
       IDENTIFICATION DIVISION.
       METHOD-ID. GETTWO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
           MOVE 7 TO RES
           GOBACK.
       END METHOD GETTWO.
       END OBJECT.
       END CLASS CIMPL.
      * Main program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CIMPL
           INTERFACE IDERIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE IDERIV.
       01 N PIC 9(3).
       PROCEDURE DIVISION.
           INVOKE CIMPL "NEW" RETURNING OBJ
           INVOKE OBJ "GETVAL" RETURNING N
           DISPLAY N
           INVOKE OBJ "GETTWO" RETURNING N
           DISPLAY N
           STOP RUN.
       END PROGRAM MAINPROG.
