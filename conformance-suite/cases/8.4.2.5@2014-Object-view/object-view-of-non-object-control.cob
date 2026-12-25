      *>--- conformance-case
      *> id: object-view-of-non-object-control
      *> rules: [2002-SR-8.4.2.5.2-1, 2014-SR-8.4.2.5.2-1,
      *>    SR-8.4.3.5.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> object-view-of-non-object:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVNOOBJ-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S9OVZC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S9OVZC.
       01 N PIC X(8) VALUE "ABC".
       01 U USAGE OBJECT REFERENCE.
       01 W PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE S9OVZC "NEW" RETURNING O.
           SET U TO O AS UNIVERSAL.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM OVNOOBJ-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. S9OVZC INHERITS FROM BASE.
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
       END CLASS S9OVZC.
