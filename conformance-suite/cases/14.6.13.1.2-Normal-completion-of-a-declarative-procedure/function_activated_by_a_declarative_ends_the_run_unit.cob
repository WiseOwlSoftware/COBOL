      *>--- conformance-case
      *> id: function_activated_by_a_declarative_ends_the_run_unit
      *> rules: [GR-14.6.13.1.2-2, 2014-GR-14.6.12.1.1-2,
      *>    2002-GR-14.5.12.1.1-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.2 (§2014:14.6.12.1.1 and §2002:14.5.12.1.1
      *> likewise): a declarative procedure does not complete normally
      *> if "Any directly or indirectly activated runtime element
      *> terminates the run unit." The declarative activates a function,
      *> which executes STOP RUN. EC-USER-ENDS is nonfatal, so after a
      *> normal completion the statement after RAISE would run. Fails
      *> if STOP RUN of the function returns to the declarative (BACK IN
      *> THE DECLARATIVE) or if the main program goes on (AFTER THE
      *> RAISE).
       >>TURN EC-USER-ENDS CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. M503NG.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       F-P.
           MOVE 1 TO R
           DISPLAY "ACTIVATED"
           STOP RUN.
       END FUNCTION M503NG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503NF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION M503NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-ENDS.
       D-1-P.
           DISPLAY "DECLARATIVE"
           MOVE FUNCTION M503NG TO W
           DISPLAY "BACK IN THE DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "START"
           RAISE EXCEPTION EC-USER-ENDS
           DISPLAY "AFTER THE RAISE"
           STOP RUN.
       END PROGRAM M503NF.
