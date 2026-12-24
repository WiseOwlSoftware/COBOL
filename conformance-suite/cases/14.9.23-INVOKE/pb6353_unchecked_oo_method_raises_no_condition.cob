*>--- conformance-case
*> id: pb6353_unchecked_oo_method_raises_no_condition
*> rules: [GR-14.9.23.4-7, DOC-A.1-102, GR-14.6.13.1.6-T13.84]
*> accept: [2002, 2023]
*> requires: [A.4.12]
*> source-format: free
*>---
      *> kb/Work PB6353 - an INVOKE of a method no class provides, whose EC-OO-METHOD checking is NOT
      *> enabled raises no exception condition, so the ACTIVATING element, which has checking
      *> enabled, never sees one.
      *>   cite.py: OK 14.9.23.4 GR7b "If the method is not found or the resources necessary to
      *>   execute the method are not available, the EC-OO-METHOD exception condition is set to exist".
      *>   cite.py: OK 14.6.13.1.1 "If no exception is detected during the execution of a statement
      *>   or if checking for an exception that occurs is not enabled, no exception condition is
      *>   raised".
      *> MAIN enables EC-OO-METHOD (its CALL statement is the activating element, with a USE
      *> declarative that would RESUME AT NEXT STATEMENT); SUB does not, and invokes a method on
      *> a universal object reference whose class implements no such method. The standard names no outcome for the
      *> unchecked INVOKE, and an INVOKE has no method to proceed with, so the
      *> implementor-defined one here is to END the run unit, as for the other unchecked
      *> violations (kb/Work PB6298).
      *> Expected: "BEFORE CALL" is displayed, then the run unit ends. Each leg fails alone: the
      *> declarative's "HANDLED" appears if the stop names the condition to MAIN's guard (the
      *> defect); "SUB CONTINUED" or "AFTER CALL" appears if anything resumes.
       >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6353MMAIN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "BEFORE CALL"
           CALL "P6353MSUB"
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM P6353MMAIN.

       >>TURN EC-OO-METHOD CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6353MSUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6353MC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       SUB-P.
           INVOKE P6353MC "NEW" RETURNING U
           INVOKE U "NOPE"
           DISPLAY "SUB CONTINUED"
           GOBACK.
       END PROGRAM P6353MSUB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6353MC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       PING-P.
           DISPLAY "PINGED".
       END METHOD PING.
       END OBJECT.
       END CLASS P6353MC.
