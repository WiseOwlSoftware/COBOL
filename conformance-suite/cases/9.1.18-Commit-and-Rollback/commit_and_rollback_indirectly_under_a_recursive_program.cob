      *>--- conformance-case
      *> id: commit_and_rollback_indirectly_under_a_recursive_program
      *> rules: [GR-9.1.18.7-p2, GR-14.9.7.4-2, GR-14.9.36.4-2]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-46, A.4.3, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:9.1.18.7: the two conditions "are also raised if a commit
      *> or rollback is attempted to be executed while under the control
      *> of a recursive runtime element."
      *> The recursive program CRIREC calls CRIMID, which calls CRIEND,
      *> which executes the two statements; neither CRIMID nor CRIEND is
      *> recursive. CRIEND is under the control of CRIREC, though CRIREC
      *> did not call it. The declarative displays the name of each
      *> condition and goes on after the statement. The main program
      *> then calls CRIMID itself: no recursive element is active, and
      *> no condition is raised. The clause of the main program is
      *> active throughout: without one, the two statements would have
      *> "the same effect as a CONTINUE statement" (§2023:14.9.7.4 GR1).
      *> Fails if only the program that directly called the one with the
      *> statement is asked: the HANDLED lines are then missing.
       >>TURN EC-FLOW-COMMIT EC-FLOW-ROLLBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRIMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "I".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CRIREC"
           DISPLAY "NOT UNDER THE RECURSIVE PROGRAM"
           CALL "CRIMID"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM CRIMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRIREC RECURSIVE.
       PROCEDURE DIVISION.
       REC-P.
           CALL "CRIMID"
           GOBACK.
       END PROGRAM CRIREC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRIMID.
       PROCEDURE DIVISION.
       MID-P.
           CALL "CRIEND"
           GOBACK.
       END PROGRAM CRIMID.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRIEND.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-COMMIT
               EC-FLOW-ROLLBACK.
       D-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS (1:16)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       STMT-S SECTION.
       STMT-P.
           COMMIT
           DISPLAY "AFTER COMMIT"
           ROLLBACK
           DISPLAY "AFTER ROLLBACK"
           GOBACK.
       END PROGRAM CRIEND.
