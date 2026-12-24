      *>--- conformance-case
      *> id: suite14_run_unit_of_two_programs
      *> rules: [GR-14.6.1-p1, 2014-GR-14.6.1-p1, 2002-GR-14.5.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.1 p1: "At runtime, the highest-level unit of a
      *> COBOL application is the run unit. A run unit is an
      *> independent entity that may be executed without communicating
      *> with, or being coordinated with, any other run unit".
      *> The run unit of this test has no file, no switch and no
      *> message, and runs to its end alone. It is one entity of more
      *> than one program: S14RUNUS keeps its working-storage from one
      *> call to the next, and its STOP RUN ends the run unit, not only
      *> itself, so the statement after the third CALL is not executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RUNUM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
           CALL "S14RUNUS"
           CALL "S14RUNUS"
           CALL "S14RUNUS"
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM S14RUNUM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RUNUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO N
           EVALUATE N
               WHEN 1 DISPLAY "CALL ONE"
               WHEN 2 DISPLAY "CALL TWO"
               WHEN OTHER
                   DISPLAY "CALL THREE"
                   STOP RUN
           END-EVALUATE
           EXIT PROGRAM.
       END PROGRAM S14RUNUS.
