      *>--- conformance-case
      *> id: apply_commit_under_a_sort_indirectly
      *> rules: [GR-12.4.6.3.4-4]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-46, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.3.4 GR4: "If a runtime element that contains an
      *> APPLY COMMIT clause is attempted to be invoked under the
      *> control of a file sort or a merge, then the EC-FLOW-APPLY
      *> exception condition is set to exist." Table 13 names the
      *> condition EC-FLOW-APPLY-COMMIT. M420ASO calls M420ASB, which
      *> has the clause. Called when the first SORT has ended, it gets
      *> M420ASB run. Called by the input procedure of the second SORT,
      *> its CALL is under the control of that SORT, and raises the
      *> condition. The declarative displays it and ends the run unit.
      *> Fails if only a CALL written in the input procedure is looked
      *> at, or if a SORT still counts when it has ended.
       >>TURN EC-FLOW-APPLY-COMMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ASM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "m420asw.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  S-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT S ON ASCENDING KEY S-REC
               INPUT PROCEDURE PLAIN-S
               OUTPUT PROCEDURE OUT-S
           DISPLAY "AFTER THE SORT"
           CALL "M420ASO"
           DISPLAY "UNDER THE SORT"
           SORT S ON ASCENDING KEY S-REC
               INPUT PROCEDURE CALL-S
               OUTPUT PROCEDURE OUT-S
           DISPLAY "NOT REACHED"
           STOP RUN.
       PLAIN-S SECTION.
       PLAIN-P.
           MOVE "A" TO S-REC
           RELEASE S-REC.
       CALL-S SECTION.
       CALL-P.
           CALL "M420ASO"
           MOVE "A" TO S-REC
           RELEASE S-REC.
       OUT-S SECTION.
       OUT-P.
           MOVE "N" TO W-EOF
           PERFORM UNTIL W-EOF = "Y"
               RETURN S AT END MOVE "Y" TO W-EOF END-RETURN
           END-PERFORM.
       END PROGRAM M420ASM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ASO.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-APPLY-COMMIT.
       D-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS (1:20)
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "M420ASB"
           DISPLAY "AFTER THE CALL"
           GOBACK.
       END PROGRAM M420ASO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ASB.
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
       END PROGRAM M420ASB.
