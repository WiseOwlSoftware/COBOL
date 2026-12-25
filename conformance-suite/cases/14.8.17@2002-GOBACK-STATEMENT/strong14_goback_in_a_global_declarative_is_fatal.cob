      *>--- conformance-case
      *> id: strong14_goback_in_a_global_declarative_is_fatal
      *> rules: [2002-GR-14.5.12.1.5-T14.18,
      *>    2014-GR-14.6.12.1.5-T14.23, 2002-GR-14.8.17.3-5,
      *>    2014-GR-14.9.17.3-5, GR-14.9.18.4-6, GR-14.6.13.1.6-T13.34]
      *> accept: {from: 2002}
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 and §2014:14.6.12.1.5 Table 14:
      *> "EC-FLOW-GLOBAL-GOBACK | Fatal". The GOBACK statement is
      *> executed within the range of a declarative procedure whose USE
      *> statement has the GLOBAL phrase (§2002:14.8.17.3 GR5). The
      *> exception procedure of the condition completes normally, and
      *> the run unit ends abnormally there because the condition is
      *> fatal. A compiler that takes it for a nonfatal one prints
      *> AFTER THE GOBACK, or BACK IN THE CALLER.
       >>TURN EC-FLOW-GLOBAL-GOBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GGA.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14GGB"
           DISPLAY "BACK IN THE CALLER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GGB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s14ggb.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FLOW SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-GLOBAL-GOBACK.
       D-FLOW-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       D-GLOB SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-GLOB-P.
           DISPLAY "GLOBAL " FS
           PERFORM D-GB-P
           DISPLAY "BACK IN THE GLOBAL ONE".
       D-GB SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-S14GG.
       D-GB-P.
           DISPLAY "BEFORE THE GOBACK"
           GOBACK
           DISPLAY "AFTER THE GOBACK".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "AFTER THE READ"
           CLOSE F
           GOBACK.
       END PROGRAM S14GGB.
       END PROGRAM S14GGA.
