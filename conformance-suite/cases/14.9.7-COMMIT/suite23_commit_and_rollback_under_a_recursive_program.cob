      *>--- conformance-case
      *> id: suite23_commit_and_rollback_under_a_recursive_program
      *> rules: [GR-14.9.7.4-2, GR-14.9.36.4-2, GR-9.1.18.7-p2,
      *>    GR-14.6.13.1.6-T13.32, GR-14.6.13.1.6-T13.39]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-46, A.4.3, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.7.4 GR2 and, for ROLLBACK, §2023:14.9.36.4 GR2: "If
      *> this statement is attempted to be executed under the control of
      *> a recursive runtime element or a file SORT or MERGE statement,
      *> then the exception condition" EC-FLOW-COMMIT or
      *> EC-FLOW-ROLLBACK "is set to exist." S23CRRS, which the
      *> RECURSIVE program S23CRRR calls, executes the two statements
      *> with checking on. Its declarative displays the name of each
      *> condition, and RESUME AT NEXT STATEMENT goes on after the
      *> statement. The COMMIT of the main program is under no recursive
      *> element and raises nothing. A compiler that sets neither
      *> condition displays no HANDLED line.
       >>TURN EC-FLOW-COMMIT EC-FLOW-ROLLBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CRRM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "I".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S23CRRR"
           COMMIT
           DISPLAY "END"
           STOP RUN.
       END PROGRAM S23CRRM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CRRR RECURSIVE.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S23CRRS"
           GOBACK.
       END PROGRAM S23CRRR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CRRS.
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
       END PROGRAM S23CRRS.
