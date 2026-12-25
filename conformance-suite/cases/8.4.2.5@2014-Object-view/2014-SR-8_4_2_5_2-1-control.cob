      *>--- conformance-case
      *> id: 2014-SR-8_4_2_5_2-1-control
      *> rules: [2014-SR-8.4.2.5.2-1, 2002-SR-8.4.2.5.2-1,
      *>    SR-8.4.3.5.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_4_2_5_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9OVZ-C.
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
       END PROGRAM S9OVZ-C.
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
