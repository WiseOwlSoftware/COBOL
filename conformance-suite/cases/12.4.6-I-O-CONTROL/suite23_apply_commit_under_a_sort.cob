      *>--- conformance-case
      *> id: suite23_apply_commit_under_a_sort
      *> rules: [GR-12.4.6.3.4-4, GR-9.1.18.7-p1,
      *>    GR-14.6.13.1.6-T13.31]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-46, A.4.3, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.3.4 GR4: "If a runtime element that contains an
      *> APPLY COMMIT clause is attempted to be invoked under the
      *> control of a file sort or a merge, then the EC-FLOW-APPLY
      *> exception condition is set to exist." Table 13 names the
      *> condition EC-FLOW-APPLY-COMMIT. The first CALL of S23ACSB is
      *> under no sort, and the program runs. The CALL in the input
      *> procedure of the SORT raises the condition, whose checking is
      *> on. The declarative of the caller displays its name and leaves
      *> it with RESUME AT END-P, a transfer the text defines
      *> (§2023:14.9.33.4 GR3), so neither the called program nor the
      *> rest of the input procedure is executed, and the SORT ends with
      *> it (§2023:14.9.40.4 GR17). A compiler that does not set the
      *> condition runs the called program a second time.
       >>TURN EC-FLOW-APPLY-COMMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23ACSM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "S23ACSW".
       DATA DIVISION.
       FILE SECTION.
       SD S.
       01 S-REC PIC X.
       WORKING-STORAGE SECTION.
       01 W-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-APPLY-COMMIT.
       D-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS (1:20)
           RESUME AT END-P.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "S23ACSB"
           SORT S ON ASCENDING KEY S-REC
               INPUT PROCEDURE IN-S
               OUTPUT PROCEDURE OUT-S
           DISPLAY "SORTED"
           STOP RUN.
       END-P.
           DISPLAY "END"
           STOP RUN.
       IN-S SECTION.
       IN-P.
           CALL "S23ACSB"
           DISPLAY "AFTER THE CALL"
           MOVE "A" TO S-REC
           RELEASE S-REC.
       OUT-S SECTION.
       OUT-P.
           PERFORM UNTIL W-EOF = "Y"
               RETURN S AT END MOVE "Y" TO W-EOF END-RETURN
           END-PERFORM.
       END PROGRAM S23ACSM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23ACSB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "I".
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "THE CALLED PROGRAM RUNS"
           GOBACK.
       END PROGRAM S23ACSB.
