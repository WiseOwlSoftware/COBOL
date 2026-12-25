      *>--- conformance-case
      *> id: suite23_apply_commit_under_a_recursive_program
      *> rules: [GR-12.4.6.3.4-3, GR-9.1.18.7-p1,
      *>    GR-14.6.13.1.6-T13.31]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-46, A.4.3, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.3.4 GR3: "If a runtime element that contains an
      *> APPLY COMMIT clause is attempted to be activated under the
      *> control of a recursive runtime element, then the EC-FLOW-APPLY
      *> exception condition is set to exist." Table 13 names the
      *> condition EC-FLOW-APPLY-COMMIT. The main program is not
      *> recursive, and S23ACRB, which has the clause, runs. The CALL of
      *> it in the RECURSIVE program S23ACRR raises the condition, whose
      *> checking is on. The declarative there displays its name and
      *> RESUME AT NEXT STATEMENT goes on after the CALL
      *> (§2023:14.9.33.4 GR2). A compiler that does not set the
      *> condition runs the called program a second time.
       >>TURN EC-FLOW-APPLY-COMMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23ACRM.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S23ACRB"
           CALL "S23ACRR"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM S23ACRM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23ACRR RECURSIVE.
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
           CALL "S23ACRB"
           DISPLAY "AFTER THE CALL"
           GOBACK.
       END PROGRAM S23ACRR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23ACRB.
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
       END PROGRAM S23ACRB.
