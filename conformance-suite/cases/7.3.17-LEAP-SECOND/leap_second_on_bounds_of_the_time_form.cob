      *>--- conformance-case
      *> id: leap_second_on_bounds_of_the_time_form
      *> rules: [GR-7.3.17.4-4, 2014-GR-7.3.15.3-4, 2014-GR-7.3.15.3-6,
      *>    GR-7.3.17.4-6]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:7.3.17.4 GR4 (§2014:7.3.15.3 GR4): "When ON is specified
      *> or implied, a standard numeric time form value shall be greater
      *> than or equal to zero and less than 86,401."
      *> Argument-2 of FORMATTED-TIME is a value in that form. Zero is
      *> the first value and 86400 the last integer in it. -1 and 86401
      *> are outside it: the argument is incorrect, and
      *> EC-ARGUMENT-FUNCTION, whose checking is on, is set to exist
      *> (§2023:15.3, §2014:15.3).
      *> Fails if ON has no upper bound or none below zero, or if it
      *> keeps the bound of OFF, 86,400.
       >>LEAP-SECOND ON
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEAPBNDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(6).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "CAUGHT"
           MOVE "NONE" TO R
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME ("hhmmss", 0) TO R
           DISPLAY "FIRST " R
           MOVE FUNCTION FORMATTED-TIME ("hhmmss", -1) TO R
           DISPLAY "BELOW " R
           MOVE FUNCTION FORMATTED-TIME ("hhmmss", 86400) TO R
           DISPLAY "LAST " R
           MOVE FUNCTION FORMATTED-TIME ("hhmmss", 86401) TO R
           DISPLAY "ABOVE " R
           STOP RUN.
