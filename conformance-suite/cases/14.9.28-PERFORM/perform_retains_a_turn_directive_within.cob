      *>--- conformance-case
      *> id: perform_retains_a_turn_directive_within
      *> rules: [GR-14.9.28.4-22, GR-14.9.28.4-14,
      *>    GR-14.6.13.1.6-T13.154]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.4 GR22: "If there is a TURN directive within
      *> the range of the PERFORM statement, the checking for that
      *> TURN directive is retained. Otherwise, any checking for an
      *> exception condition specified in a WHEN phrase is not
      *> enabled."
      *> A TURN directive may not be written within the statement
      *> (§2023:7.3.25.3 SR5), but the range is wider: it "includes
      *> all statements that are executed as the result of a transfer
      *> of control in the range", and they "need not appear
      *> consecutively in the source element" (GR1). ON-P, which
      *> imperative-statement-1 performs, has the directive for
      *> EC-USER-C. One WHEN phrase names EC-USER-C, another
      *> EC-USER-A. After END-PERFORM checking for EC-USER-C is
      *> retained, and its USE procedure runs. EC-USER-A was enabled by
      *> the WHEN phrase only: its USE procedure does not run. A
      *> compiler that turns off every condition of a WHEN phrase at
      *> the end loses the line of EC-USER-C. §2023:14.9.28.4 GR14: before END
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
           GO TO TEST-P.
       ON-P.
       >>TURN EC-USER-C CHECKING ON
           DISPLAY "WITHIN".
       TEST-P.
           PERFORM
               PERFORM ON-P
           WHEN EC-USER-A
               DISPLAY "WHEN A: WRONG"
           WHEN EC-USER-C
               DISPLAY "WHEN C: WRONG"
           END-PERFORM
           RAISE EXCEPTION EC-USER-C
           DISPLAY "AFTER C"
           RAISE EXCEPTION EC-USER-A
           DISPLAY "AFTER A"
           STOP RUN.
