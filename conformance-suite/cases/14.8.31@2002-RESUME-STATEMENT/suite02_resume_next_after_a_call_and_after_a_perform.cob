      *>--- conformance-case
      *> id: suite02_resume_next_after_a_call_and_after_a_perform
      *> rules: [2002-GR-14.8.31.3-2, 2014-GR-14.9.31.3-2,
      *>    GR-14.9.33.4-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.31.3 GR2b: "If the exception condition was
      *> propagated from an activated runtime entity, the applicable
      *> statement is the CALL or INVOKE statement that activated the
      *> entity"; GR2c: "the applicable statement is the lowest level
      *> statement, not the containing statement"; and for a
      *> declarative procedure that a PERFORM of the nondeclarative
      *> portion executes, "control is transferred to an implicit
      *> CONTINUE statement immediately following the last statement of
      *> the terminating procedure referenced in that PERFORM
      *> statement." The division by zero in S02RNS is fatal and
      *> propagates to the CALL. RESUME goes on after the CALL, inside
      *> the IF: not in S02RNS after the DIVIDE, and not after the
      *> END-IF. The PERFORM of D-A THRU D-C returns from the RESUME in
      *> D-A, past D-B and D-C.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RNM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC X VALUE "Y".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-A.
           DISPLAY "D-A"
           RESUME AT NEXT STATEMENT.
       D-B.
           DISPLAY "D-B".
       D-C.
           DISPLAY "D-C".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           IF F = "Y"
               CALL "S02RNS"
               DISPLAY "AFTER THE CALL"
           END-IF
           DISPLAY "AFTER THE IF"
           PERFORM D-A THRU D-C
           DISPLAY "AFTER THE PERFORM"
           STOP RUN.
       END PROGRAM S02RNM.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       01 Q PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "SUB"
           DIVIDE Z INTO Q
           DISPLAY "SUB AFTER THE DIVIDE"
           GOBACK.
       END PROGRAM S02RNS.
