      *>--- conformance-case
      *> id: strong23_flow_global_exit_is_not_propagated
      *> rules: [GR-14.6.13.1.3-6]
      *> accept: {from: 2023}
      *> requires: [A.3-44, A.3-46, A.4.12]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.3: "If checking for the exception condition is
      *> enabled, and the exception condition is neither
      *> EC-FLOW-GLOBAL-EXIT nor EC-FLOW-GLOBAL-GOBACK, and there is an
      *> applicable PROPAGATE ON directive, the exception condition is
      *> propagated". Both called programs are under PROPAGATE ON and
      *> have no USE statement. The first raises EC-FLOW-USE, which
      *> is propagated: the procedure of the caller for EC-FLOW prints
      *> it and resumes. The second raises EC-FLOW-GLOBAL-EXIT, which
      *> is not propagated: the run unit ends abnormally. No rule of a
      *> statement sets that condition at 2023, so a RAISE does.
      *> Fails if EC-FLOW-GLOBAL-EXIT is propagated: the procedure of
      *> the caller prints it, and AFTER THE SECOND CALL follows.
       >>TURN EC-FLOW CHECKING ON
       PROGRAM-ID. S23GXM.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW.
       D-1-P.
           DISPLAY "PROPAGATED "
               FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "S23GXR"
           DISPLAY "AFTER THE FIRST CALL"
           CALL "S23GXE"
           DISPLAY "AFTER THE SECOND CALL"
           STOP RUN.
       END PROGRAM S23GXM.
       >>PROPAGATE ON
       PROGRAM-ID. S23GXR.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RAISES EC-FLOW-USE"
           RAISE EXCEPTION EC-FLOW-USE
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM S23GXR.
       PROGRAM-ID. S23GXE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "RAISES EC-FLOW-GLOBAL-EXIT"
           RAISE EXCEPTION EC-FLOW-GLOBAL-EXIT
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM S23GXE.
