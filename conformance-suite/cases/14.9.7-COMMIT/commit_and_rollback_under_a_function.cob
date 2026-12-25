      *>--- conformance-case
      *> id: commit_and_rollback_under_a_function
      *> rules: [GR-14.9.7.4-2, GR-14.9.36.4-2]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-46, A.4.3, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.7.4 GR2 and, for ROLLBACK, §2023:14.9.36.4 GR2: "If
      *> this statement is attempted to be executed under the control
      *> of a recursive runtime element or a file SORT or MERGE
      *> statement, then the exception condition" EC-FLOW-COMMIT or
      *> EC-FLOW-ROLLBACK "is set to exist."
      *> "Functions and methods are always recursive." (§2023:8.6.6)
      *> The function COMFUF calls COMFUS, a program that is not
      *> recursive and executes the two statements with checking on.
      *> Its declarative displays the name of each condition. The
      *> COMMIT of the main program is under no recursive element and
      *> raises nothing. Fails if only a program with the RECURSIVE
      *> clause or a method counts as a recursive element.
       >>TURN EC-FLOW-COMMIT EC-FLOW-ROLLBACK CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. COMFUF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
       P-1.
           CALL "COMFUS"
           MOVE 7 TO RES
           GOBACK.
       END FUNCTION COMFUF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMFUM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION COMFUF.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "I".
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE COMFUF() TO N
           COMMIT
           IF N = 7 DISPLAY "END" ELSE DISPLAY "NO VALUE" END-IF
           STOP RUN.
       END PROGRAM COMFUM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMFUS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-COMMIT
               EC-FLOW-ROLLBACK.
       D-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS (1:16)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           COMMIT
           DISPLAY "AFTER COMMIT"
           ROLLBACK
           DISPLAY "AFTER ROLLBACK"
           GOBACK.
       END PROGRAM COMFUS.
