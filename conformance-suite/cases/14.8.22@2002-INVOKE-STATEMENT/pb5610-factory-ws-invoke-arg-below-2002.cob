      *>--- conformance-case
      *> id: pb5610-factory-ws-invoke-arg-below-2002
      *> rules: [2002-SR-14.8.22.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5610 - the edition floor of the positive golden
      *> pb5610_factory_ws_invoke_arg: CLASS-ID, FACTORY and INVOKE are
      *> COBOL 2002 features, so the program cannot be written at
      *> --std 85 (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5610M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P5610D.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE P5610D "FRUN".
           STOP RUN.
       END PROGRAM PB5610M.

       IDENTIFICATION DIVISION.
       CLASS-ID. P5610B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. BBUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
           ADD 1 TO LK-N.
       END METHOD BBUMP.
       END FACTORY.
       END CLASS P5610B.

       IDENTIFICATION DIVISION.
       CLASS-ID. P5610D INHERITS FROM P5610B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P5610B
           CLASS P5610D.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FD1 PIC 9(2) VALUE 5.
       01 FREF USAGE OBJECT REFERENCE FACTORY OF P5610D.
       PROCEDURE DIVISION.
       METHOD-ID. FRUN.
       PROCEDURE DIVISION.
           INVOKE SELF "FBUMP" USING FD1.
           DISPLAY "SELF FD1=" FD1.
           INVOKE SUPER "BBUMP" USING FD1.
           DISPLAY "SUPER FD1=" FD1.
           INVOKE P5610D "FBUMP" USING FD1.
           DISPLAY "CLASS FD1=" FD1.
           SET FREF TO P5610D.
           INVOKE FREF "FBUMP" USING FD1.
           DISPLAY "FREF FD1=" FD1.
       END METHOD FRUN.
       METHOD-ID. FBUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(2).
       PROCEDURE DIVISION USING LK-N.
           ADD 1 TO LK-N.
       END METHOD FBUMP.
       END FACTORY.
       END CLASS P5610D.
