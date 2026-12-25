      *>--- conformance-case
      *> id: perform_retains_a_turn_directive_within
      *> rules: [GR-14.9.28.4-22, GR-14.9.28.4-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.4 GR22: "If there is a TURN directive within
      *> the range of the PERFORM statement, the checking for that
      *> TURN directive is retained. Otherwise, any checking for an
      *> exception condition specified in a WHEN phrase is not
      *> enabled."
      *> Checking for EC-USER-C is turned on within the PERFORM
      *> statement, and its USE procedure runs after END-PERFORM.
      *> EC-USER-A was enabled by the WHEN phrase only: its USE
      *> procedure does not run. §2023:14.9.28.4 GR14: before END
      *> PERFORM stands "an implicit TURN directive with OFF specified
      *> for any exception conditions that were implicitly turned on".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRFTRNKP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-A SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-A.
       D-A-P.
           DISPLAY "USE EC-USER-A: WRONG".
       D-C SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-C.
       D-C-P.
           DISPLAY "USE EC-USER-C".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           PERFORM
       >>TURN EC-USER-C CHECKING ON
               DISPLAY "WITHIN"
           WHEN EC-USER-A
               DISPLAY "WHEN: WRONG"
           END-PERFORM
           RAISE EXCEPTION EC-USER-C
           DISPLAY "AFTER C"
           RAISE EXCEPTION EC-USER-A
           DISPLAY "AFTER A"
           STOP RUN.
