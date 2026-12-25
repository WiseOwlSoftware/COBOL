      *>--- conformance-case
      *> id: resume_after_a_propagated_condition
      *> rules: [2014-GR-14.9.31.3-2, GR-14.9.33.4-2, DOC-A.4.12-1]
      *> accept: {from: 2014}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.33.4 GR2 a) (§2014:14.9.31.3 GR2): "If the
      *> exception condition was propagated from an activated runtime
      *> entity, the applicable statement is the CALL or INVOKE
      *> statement that activated the entity", and the implicit
      *> CONTINUE statement follows its end.
      *> The CALL is the first statement of a branch: control goes on
      *> in the branch, not behind END-IF, and not in the program
      *> that raised the condition.
       >>TURN EC-USER-A CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLG PIC X VALUE "Y".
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
           IF FLG = "Y"
               CALL "PROPSUB"
               DISPLAY "AFTER THE CALL"
           ELSE
               DISPLAY "ELSE: WRONG"
           END-IF
           DISPLAY "AFTER THE IF"
           STOP RUN.
       END PROGRAM PROPMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROPSUB.
       PROCEDURE DIVISION RAISING EC-USER-A.
       SUB-P.
           DISPLAY "CALLED"
           GOBACK RAISING EXCEPTION EC-USER-A.
       SUB-Q.
           DISPLAY "AFTER GOBACK: WRONG".
       END PROGRAM PROPSUB.
