      *>--- conformance-case
      *> id: suite23_turn_default_is_off
      *> rules: [GR-7.3.25.4-1, 2002-GR-7.2.19.3-2, 2014-GR-7.3.20.3-2,
      *>    GR-7.3.25.4-2, 2002-GR-7.2.19.3-1, 2014-GR-7.3.20.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.4 GR1: "The default TURN directive is '>>TURN
      *> EC-ALL CHECKING OFF'." The exception condition of the STRING
      *> statements, EC-OVERFLOW-STRING, is nonfatal, and "If checking
      *> is not enabled, execution continues as if the exception did
      *> not occur" (§2023:14.6.13.1.4). So the declarative does not
      *> run for the first statement, which no TURN directive precedes.
      *> It runs for the second, after a directive with ON, and not for
      *> the third, after the directive GR1 gives as the default.
      *> Fails if checking is on without a directive: CHECKED is shown
      *> before 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23TURND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-S PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       D-P.
           DISPLAY "CHECKED".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           STRING "ABCD" DELIMITED BY SIZE INTO W-S
           DISPLAY "1"
       >>TURN EC-OVERFLOW-STRING CHECKING ON
           STRING "ABCD" DELIMITED BY SIZE INTO W-S
           DISPLAY "2"
       >>TURN EC-ALL CHECKING OFF
           STRING "ABCD" DELIMITED BY SIZE INTO W-S
           DISPLAY "3"
           STOP RUN.
