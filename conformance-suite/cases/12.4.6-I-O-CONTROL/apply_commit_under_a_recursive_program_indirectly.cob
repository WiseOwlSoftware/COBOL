      *>--- conformance-case
      *> id: apply_commit_under_a_recursive_program_indirectly
      *> rules: [GR-12.4.6.3.4-3]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-46, A.4.3, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.3.4 GR3: "If a runtime element that contains an
      *> APPLY COMMIT clause is attempted to be activated under the
      *> control of a recursive runtime element, then the EC-FLOW-APPLY
      *> exception condition is set to exist." Table 13 names the
      *> condition EC-FLOW-APPLY-COMMIT. M420AIO is no recursive
      *> program and calls M420AIB, which has the clause. Called by the
      *> main program, it gets M420AIB run. Called by the RECURSIVE
      *> program M420AIR, its CALL is under the control of that program
      *> too, and raises the condition. When M420AIR has returned, no
      *> recursive runtime element is active, and M420AIB runs again.
      *> Fails if only the program that holds the CALL is looked at, or
      *> if the recursive program still counts after its return.
       >>TURN EC-FLOW-APPLY-COMMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420AIM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FROM THE MAIN PROGRAM"
           CALL "M420AIO"
           DISPLAY "FROM THE RECURSIVE PROGRAM"
           CALL "M420AIR"
           DISPLAY "AFTER THE RECURSIVE PROGRAM"
           CALL "M420AIO"
           STOP RUN.
       END PROGRAM M420AIM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420AIR IS RECURSIVE.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M420AIO"
           GOBACK.
       END PROGRAM M420AIR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420AIO.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-APPLY-COMMIT.
       D-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS (1:20)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "M420AIB"
           DISPLAY "AFTER THE CALL"
           GOBACK.
       END PROGRAM M420AIO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420AIB.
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
       END PROGRAM M420AIB.
