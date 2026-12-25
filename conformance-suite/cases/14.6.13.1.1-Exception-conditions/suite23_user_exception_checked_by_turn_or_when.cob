      *>--- conformance-case
      *> id: suite23_user_exception_checked_by_turn_or_when
      *> rules: [SR-14.6.13.1.1-p8, GR-14.6.13.1.1-p9]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.1: "Checking is not enabled unless the TURN
      *> directive or WHEN phrase of the PERFORM statement is used to
      *> enable checking for the exception." EC-USER-B2 is raised three
      *> times: with no checking, in a PERFORM whose WHEN phrase names
      *> it, and after a TURN directive. The declarative runs for the
      *> last alone, the WHEN phrase for the second. A compiler that
      *> checks every user-defined condition runs the declarative at
      *> the first RAISE too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23UECK.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-B2.
       D-1-P.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           RAISE EXCEPTION EC-USER-B2
           DISPLAY "AFTER THE FIRST"
           PERFORM
               RAISE EXCEPTION EC-USER-B2
           WHEN EC-USER-B2
               DISPLAY "WHEN PHRASE"
           END-PERFORM
           DISPLAY "AFTER THE SECOND".
       >>TURN EC-USER-B2 CHECKING ON
       MAIN-2.
           RAISE EXCEPTION EC-USER-B2
           DISPLAY "AFTER THE THIRD"
           STOP RUN.
