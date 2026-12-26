      *>--- conformance-case
      *> id: ec_flow_under_a_function_and_a_method
      *> rules: [GR-9.1.18.7-p1, GR-9.1.18.7-p2, GR-14.6.13.1.2-1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-46, A.4.3, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:9.1.18.7: the condition is raised "when an APPLY COMMIT
      *> clause is attempted to be activated in a runtime element that
      *> is invoked by a recursive runtime element"; "EC-FLOW-COMMIT
      *> and EC-FLOW-ROLLBACK are also raised if a commit or rollback
      *> is attempted to be executed while under the control of a
      *> recursive runtime element." §2023:8.6.6: "Functions and
      *> methods are always recursive." Table 13 names the first
      *> condition EC-FLOW-APPLY-COMMIT.
      *> The function ECFLFN and the method DOWORK each call ECFLB1,
      *> which has the clause, and ECFLB2, which executes the two
      *> statements; none of the programs is RECURSIVE. Checking is on.
      *> The first CALL raises the condition in the function and in the
      *> method, and ECFLB1 does not run; the statements of ECFLB2
      *> raise theirs there. RESUME AT NEXT STATEMENT goes on after
      *> each. The main program is under no recursive element, so its
      *> own CALL of ECFLB1 raises nothing.
      *> Fails if a program with the RECURSIVE attribute alone is taken
      *> for a recursive runtime element: ECFLB1 then runs, and ECFLB2
      *> displays its AFTER lines without the conditions.
       >>TURN EC-FLOW CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ECFLFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-APPLY-COMMIT.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS (1:20)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       F-S SECTION.
       F-P.
           CALL "ECFLB1"
           CALL "ECFLB2"
           MOVE 1 TO R
           GOBACK.
       END FUNCTION ECFLFN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECFLMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ECFLFN
           CLASS ECFLCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01 O USAGE OBJECT REFERENCE ECFLCL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN"
           CALL "ECFLB1"
           DISPLAY "FUNCTION"
           MOVE FUNCTION ECFLFN TO N
           DISPLAY "METHOD"
           INVOKE ECFLCL "NEW" RETURNING O
           INVOKE O "DOWORK"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM ECFLMAIN.
       IDENTIFICATION DIVISION.
       CLASS-ID. ECFLCL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. DOWORK.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-APPLY-COMMIT.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS (1:20)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M-S SECTION.
       M-P.
           CALL "ECFLB1"
           CALL "ECFLB2".
       END METHOD DOWORK.
       END OBJECT.
       END CLASS ECFLCL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECFLB1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "I".
       PROCEDURE DIVISION.
       B1-P.
           DISPLAY "THE PROGRAM WITH THE CLAUSE RUNS"
           GOBACK.
       END PROGRAM ECFLB1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECFLB2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-COMMIT
               EC-FLOW-ROLLBACK.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS (1:16)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       B2-S SECTION.
       B2-P.
           COMMIT
           DISPLAY "AFTER COMMIT"
           ROLLBACK
           DISPLAY "AFTER ROLLBACK"
           GOBACK.
       END PROGRAM ECFLB2.
