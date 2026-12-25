*>--- conformance-case
*> id: pb6298_raise_fatal_unchecked_raises_no_condition
*> rules: [GR-14.9.29.4-1, GR-14.6.13.1.3-8, GR-14.6.13.1.6-T13.11]
*> accept: [2002, 2023]
*> requires: [A.4.12]
*> source-format: free
*>---
      *> kb/Work PB6298 (review R1-1) - the RAISE arm of
      *> pb6298_unchecked_abort_raises_no_condition: a RAISE of a FATAL
      *> exception-name whose checking is NOT enabled raises no exception
      *> condition, so an ACTIVATING element that has checking enabled
      *> never sees one.
      *>   cite.py: OK 14.6.13.1.1 "If no exception is detected during the
      *>   execution of a statement or if checking for an exception that
      *>   occurs is not enabled, no exception condition is raised".
      *>   cite.py: OK 14.6.13.1.3 GR8 "If checking for the exception
      *>   condition is not enabled, the implementor defines whether or not
      *>   execution will continue".
      *> MAIN enables EC-BOUND-REF-MOD (its CALL statement activates SUB,
      *> with a USE declarative that would RESUME AT NEXT STATEMENT); SUB
      *> does not, and RAISEs EC-BOUND-REF-MOD (fatal, Table 13). Nothing is
      *> raised in SUB, so nothing reaches MAIN's guard. Whether the run
      *> unit goes on after the RAISE is the implementor's (GR8), so the
      *> program displays nothing after it.
      *> Expected: "BEFORE CALL". Fails if MAIN's declarative runs for the
      *> unraised condition: it displays "HANDLED".
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6298RMAIN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "BEFORE CALL"
           CALL "P6298RSUB"
           STOP RUN.
       END PROGRAM P6298RMAIN.

       >>TURN EC-BOUND-REF-MOD CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6298RSUB.
       PROCEDURE DIVISION.
       SUB-P.
           RAISE EXCEPTION EC-BOUND-REF-MOD
           GOBACK.
       END PROGRAM P6298RSUB.
