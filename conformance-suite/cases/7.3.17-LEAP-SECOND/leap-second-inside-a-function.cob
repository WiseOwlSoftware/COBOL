      *>--- conformance-case
      *> id: leap-second-inside-a-function
      *> rules: [SR-7.3.17.3-1, 2014-SR-7.3.15.2-1, 2002-SR-7.2.14.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: leap_second_and_propagate_between_the_units
      *> source-format: fixed
      *>---
      *> §2023:7.3.17.3 SR1 (the same in 2014 and 2002): "The
      *> LEAP-SECOND directive shall not be specified within a
      *> compilation unit." The compilation unit is a function
      *> definition.
      *> Fails if the marked line is accepted in silence: a compiler
      *> for which only a program is such a unit.
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UNITFUN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-R PIC X.
<<     >>LEAP-SECOND OFF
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
