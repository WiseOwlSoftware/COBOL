      *>--- conformance-case
      *> id: leap_second_and_propagate_between_the_units
      *> rules: [SR-7.3.17.3-1, 2014-SR-7.3.15.2-1, 2002-SR-7.2.14.2-1,
      *>    SR-7.3.21.3-1, 2014-SR-7.3.18.2-1, 2002-SR-7.2.17.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.17.3 SR1 and §2023:7.3.21.3 SR1 (the same in 2014
      *> and 2002) forbid the two directives within a compilation unit
      *> only. Here they stand before the first unit, a function
      *> definition, and again between it and the second, a program
      *> that contains another. The control of
      *> leap-second-inside-a-function,
      *> leap-second-before-a-contained-program,
      *> propagate-inside-a-function,
      *> propagate-before-a-contained-program.
      *> Fails if a directive after the first unit is refused.
       >>LEAP-SECOND OFF
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UNITFUN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-R PIC X.
       PROCEDURE DIVISION RETURNING L-R.
       MAIN-P.
           MOVE "F" TO L-R
           GOBACK.
       END FUNCTION UNITFUN.
       >>LEAP-SECOND OFF
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNITOUT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UNITFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE UNITFUN() TO R
           DISPLAY R
           CALL "UNITIN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNITIN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "INNER"
           GOBACK.
       END PROGRAM UNITIN.
       END PROGRAM UNITOUT.
