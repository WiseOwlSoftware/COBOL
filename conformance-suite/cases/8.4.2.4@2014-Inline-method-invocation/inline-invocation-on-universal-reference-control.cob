      *>--- conformance-case
      *> id: inline-invocation-on-universal-reference-control
      *> rules: [2002-SR-8.4.2.4.2-2, 2014-SR-8.4.2.4.2-2,
      *>    SR-8.4.3.4.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> inline-invocation-on-universal-reference:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ILUNIV-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S9ILZC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S9ILZC.
       01 N PIC X(8) VALUE "ABC".
       01 U USAGE OBJECT REFERENCE.
       01 W PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE S9ILZC "NEW" RETURNING O.
           SET U TO O.
           MOVE O :: "NAME" TO W.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM ILUNIV-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. S9ILZC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. NAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC X(8).
       PROCEDURE DIVISION RETURNING LK.
           MOVE "OBJECT" TO LK.
       END METHOD NAME.
       END OBJECT.
       END CLASS S9ILZC.
