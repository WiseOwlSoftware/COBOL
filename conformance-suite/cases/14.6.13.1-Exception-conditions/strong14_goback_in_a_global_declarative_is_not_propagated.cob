      *>--- conformance-case
      *> id: strong14_goback_in_a_global_declarative_is_not_propagated
      *> rules: [GR-14.6.13.1.3-6, 2014-GR-14.6.12.1.2-3,
      *>    2002-GR-14.5.12.1.2-3]
      *> accept: {from: 2002}
      *> requires: [A.3-44, A.3-46, A.4.12]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.3: "If checking for the exception condition is
      *> enabled, and the exception condition is neither
      *> EC-FLOW-GLOBAL-EXIT nor EC-FLOW-GLOBAL-GOBACK, and there is an
      *> applicable PROPAGATE ON directive, the exception condition is
      *> propagated". S14NPS is under PROPAGATE ON and its GOBACK in
      *> the range of its own global declarative sets
      *> EC-FLOW-GLOBAL-GOBACK. That condition is not propagated: the
      *> run unit ends abnormally. If it were propagated, the caller's
      *> procedure for EC-FLOW would print.
       >>TURN EC-FLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NPM.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW.
       D-1-P.
           DISPLAY "PROPAGATED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "START"
           CALL "S14NPS"
           DISPLAY "AFTER THE CALL"
           STOP RUN.
       END PROGRAM S14NPM.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NPS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F ASSIGN TO "S14NPS.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-1-P.
           DISPLAY "GLOBAL PROCEDURE " FS
           PERFORM D-2-P
           DISPLAY "NOT REACHED".
       D-2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-NEVER.
       D-2-P.
           DISPLAY "LEAVING"
           GOBACK.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN INPUT F
           READ F
           DISPLAY "AFTER THE READ"
           GOBACK.
       END PROGRAM S14NPS.
