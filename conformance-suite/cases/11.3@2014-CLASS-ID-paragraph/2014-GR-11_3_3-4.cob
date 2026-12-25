      *>--- conformance-case
      *> id: 2014-GR-11_3_3-4
      *> rules: [2002-GR-11.2.3-4, 2014-GR-11.3.3-4, GR-11.3.4-4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2014:11.3.3 GR4 (§2002:11.2.3 GR4, §2023:11.3.4 GR4): "If the
      *> same class is inherited more than once, then only one copy of
      *> the data for that class is added to class-name-1."
      *> G24D inherits G24A through G24B and through G24C, and the data
      *> is that of the factory object. SHOWB reads V by the method that
      *> G24B inherits (SUPER), SHOWC by the one that G24C inherits.
      *> What SETV stored is seen by both. A factory object with a copy
      *> of V for each path shows its initial value, --, on one of them.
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
           INVOKE SUPER "GETV" RETURNING T.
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
           INVOKE SUPER "GETV" RETURNING T.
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
