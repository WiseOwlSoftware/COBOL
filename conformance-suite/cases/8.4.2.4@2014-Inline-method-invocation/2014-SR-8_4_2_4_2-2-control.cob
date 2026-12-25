      *>--- conformance-case
      *> id: 2014-SR-8_4_2_4_2-2-control
      *> rules: [2014-SR-8.4.2.4.2-2, 2002-SR-8.4.2.4.2-2,
      *>    SR-8.4.3.4.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_4_2_4_2-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9ILZ-C.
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
           MOVE O :: "NAME" TO W.
           DISPLAY W
           STOP RUN.
       END PROGRAM S9ILZ-C.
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
