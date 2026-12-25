      *>--- conformance-case
      *> id: resume_after_a_condition_propagated_by_a_method
      *> rules: [2014-GR-14.9.31.3-2, GR-14.9.33.4-2]
      *> accept: {from: 2014}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.33.4 GR2 a) 2 (§2014:14.9.31.3 GR2 a) 2): "If the
      *> exception condition was propagated from an activated runtime
      *> entity, the applicable statement is the CALL or INVOKE
      *> statement that activated the entity, or, for an inline
      *> invocation or a function invocation, it is the statement in
      *> which the inline invocation or function invocation was
      *> specified."
      *> RESUME AT NEXT STATEMENT goes on after the INVOKE statement,
      *> and then after the MOVE statement that holds the inline
      *> invocation.
      *> Fails if it goes on in the method, in the declarative, at a
      *> later statement, or ends the run unit.
       >>TURN EC-USER-A CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. PROPCLS.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. PROPM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R RAISING EC-USER-A.
       M-P.
           DISPLAY "IN THE METHOD"
           MOVE "R" TO R
           GOBACK RAISING EXCEPTION EC-USER-A.
       M-Q.
           DISPLAY "AFTER GOBACK: WRONG".
       END METHOD PROPM.
       END FACTORY.
       END CLASS PROPCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPMETH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PROPCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-A.
       D-1-P.
           DISPLAY "USE EC-USER-A"
           RESUME AT NEXT STATEMENT.
       D-1-Q.
           DISPLAY "AFTER RESUME: WRONG".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           INVOKE PROPCLS "PROPM" RETURNING X
           DISPLAY "AFTER THE INVOKE"
           MOVE PROPCLS :: "PROPM" TO X
           DISPLAY "AFTER THE MOVE"
           STOP RUN.
       END PROGRAM PROPMETH.
