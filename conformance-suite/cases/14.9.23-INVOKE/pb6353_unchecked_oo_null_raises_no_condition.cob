*>--- conformance-case
*> id: pb6353_unchecked_oo_null_raises_no_condition
*> rules: [GR-14.9.23.4-5]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6353 - an INVOKE on a null object reference whose EC-OO-NULL checking is NOT
      *> enabled raises no exception condition, so the ACTIVATING element, which has checking
      *> enabled, never sees one.
      *>   cite.py: OK 14.9.23.4 GR5 "If identifier-1 is null, the EC-OO-NULL exception condition
      *>   is set to exist and execution of the INVOKE statement is terminated".
      *>   cite.py: OK 14.6.13.1.1 "If no exception is detected during the execution of a statement
      *>   or if checking for an exception that occurs is not enabled, no exception condition is
      *>   raised".
      *> MAIN enables EC-OO-NULL (its CALL statement is the activating element, with a USE
      *> declarative that would RESUME AT NEXT STATEMENT); SUB does not, and invokes a method on
      *> an object reference that was never given an object. The standard names no outcome for the
      *> unchecked INVOKE, and a typed INVOKE has no receiver to proceed with, so the
      *> implementor-defined one here is to END the run unit, as for the other unchecked
      *> violations (kb/Work PB6298).
      *> Expected: "BEFORE CALL" is displayed, then the run unit ends. Each leg fails alone: the
      *> declarative's "HANDLED" appears if the stop names the condition to MAIN's guard (the
      *> defect); "SUB CONTINUED" or "AFTER CALL" appears if anything resumes.
       >>TURN EC-OO-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6353MAIN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-NULL.
       H-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "BEFORE CALL"
           CALL "P6353SUB"
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM P6353MAIN.

       >>TURN EC-OO-NULL CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6353SUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6353C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE P6353C.
       PROCEDURE DIVISION.
       SUB-P.
           INVOKE O "PING"
           DISPLAY "SUB CONTINUED"
           GOBACK.
       END PROGRAM P6353SUB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6353C.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       PING-P.
           DISPLAY "PINGED".
       END METHOD PING.
       END OBJECT.
       END CLASS P6353C.
