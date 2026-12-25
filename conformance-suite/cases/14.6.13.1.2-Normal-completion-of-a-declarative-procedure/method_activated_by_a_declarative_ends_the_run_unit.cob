      *>--- conformance-case
      *> id: method_activated_by_a_declarative_ends_the_run_unit
      *> rules: [GR-14.6.13.1.2-2, 2014-GR-14.6.12.1.1-2,
      *>    2002-GR-14.5.12.1.1-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.2 (§2014:14.6.12.1.1 and §2002:14.5.12.1.1
      *> likewise): a declarative procedure does not complete normally
      *> if "Any directly or indirectly activated runtime element
      *> terminates the run unit." The declarative activates a method,
      *> which executes STOP RUN. EC-USER-ENDS is nonfatal, so after a
      *> normal completion the statement after RAISE would run. Fails
      *> if STOP RUN of the method returns to the declarative (BACK IN
      *> THE DECLARATIVE) or if the main program goes on (AFTER THE
      *> RAISE).
       >>TURN EC-USER-ENDS CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. M503NC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "ACTIVATED"
           STOP RUN.
       END METHOD M.
       END FACTORY.
       END CLASS M503NC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503NM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M503NC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-ENDS.
       D-1-P.
           DISPLAY "DECLARATIVE"
           INVOKE M503NC "M"
           DISPLAY "BACK IN THE DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "START"
           RAISE EXCEPTION EC-USER-ENDS
           DISPLAY "AFTER THE RAISE"
           STOP RUN.
       END PROGRAM M503NM.
