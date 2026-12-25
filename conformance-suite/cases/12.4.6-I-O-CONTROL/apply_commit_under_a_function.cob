      *>--- conformance-case
      *> id: apply_commit_under_a_function
      *> rules: [GR-12.4.6.3.4-3]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-46, A.4.3, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.3.4 GR3: "If a runtime element that contains an
      *> APPLY COMMIT clause is attempted to be activated under the
      *> control of a recursive runtime element, then the EC-FLOW-APPLY
      *> exception condition is set to exist." Table 13 names the
      *> condition EC-FLOW-APPLY-COMMIT. "Functions and methods are
      *> always recursive." (§2023:8.6.6), so the CALL in the function
      *> raises it. The same program called by the main program, which
      *> is not recursive, runs. The declarative of the function
      *> displays the condition, and RESUME AT NEXT STATEMENT goes on
      *> after the CALL.
      *> Fails if only a program with the RECURSIVE clause counts: then
      *> the called program runs a second time.
       >>TURN EC-FLOW-APPLY-COMMIT CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. M420AFF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-APPLY-COMMIT.
       D-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS (1:20)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "M420AFB"
           DISPLAY "AFTER THE CALL"
           MOVE "BACK" TO R
           GOBACK.
       END FUNCTION M420AFF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420AFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION M420AFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M420AFB"
           MOVE FUNCTION M420AFF TO X
           DISPLAY X
           STOP RUN.
       END PROGRAM M420AFM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420AFB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "I".
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "THE CALLED PROGRAM RUNS"
           GOBACK.
       END PROGRAM M420AFB.
