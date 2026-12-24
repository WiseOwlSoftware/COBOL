      *>--- conformance-case
      *> id: 2014-GR-11_3_3-4
      *> rules: [2014-GR-11.3.3-4]
      *> accept: [2014]
      *> requires: [2014-A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.3.3 GR4 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G24D.
       PROCEDURE DIVISION.
           INVOKE G24D "SETV"
           INVOKE G24D "SHOWB"
           INVOKE G24D "SHOWC"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       CLASS-ID. G24A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(2) VALUE "--".
       PROCEDURE DIVISION.
       METHOD-ID. SETV.
       PROCEDURE DIVISION.
           MOVE "X1" TO V.
       END METHOD SETV.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE V TO R.
       END METHOD GETV.
       END FACTORY.
       END CLASS G24A.
       IDENTIFICATION DIVISION.
       CLASS-ID. G24B INHERITS FROM G24A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G24A.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWB.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 T PIC X(2).
       PROCEDURE DIVISION.
           INVOKE SELF "GETV" RETURNING T.
           DISPLAY "SHOWB " T.
       END METHOD SHOWB.
       END FACTORY.
       END CLASS G24B.
       IDENTIFICATION DIVISION.
       CLASS-ID. G24C INHERITS FROM G24A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G24A.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWC.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 T PIC X(2).
       PROCEDURE DIVISION.
           INVOKE SELF "GETV" RETURNING T.
           DISPLAY "SHOWC " T.
       END METHOD SHOWC.
       END FACTORY.
       END CLASS G24C.
       IDENTIFICATION DIVISION.
       CLASS-ID. G24D INHERITS FROM G24B G24C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G24B
           CLASS G24C.
       END CLASS G24D.
