      *>--- conformance-case
      *> id: strong14_exit_in_a_global_declarative_is_fatal
      *> rules: [2002-GR-14.5.12.1.5-T14.17,
      *>    2014-GR-14.6.12.1.5-T14.22, 2002-GR-14.8.13.3-2,
      *>    2014-GR-14.9.13.3-2]
      *> accept: [2002, 2014]
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 and §2014:14.6.12.1.5 Table 14:
      *> "EC-FLOW-GLOBAL-EXIT | Fatal". The EXIT PROGRAM statement is
      *> executed within the range of a declarative procedure whose USE
      *> statement has the GLOBAL phrase (§2002:14.8.13.3 GR2). The
      *> exception procedure of the condition completes normally, and
      *> the run unit ends abnormally there because the condition is
      *> fatal. A compiler that takes it for a nonfatal one prints
      *> AFTER THE EXIT, or BACK IN THE CALLER.
       >>TURN EC-FLOW-GLOBAL-EXIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GXA.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14GXB"
           DISPLAY "BACK IN THE CALLER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GXB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s14gxb.dat"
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
           USE AFTER EXCEPTION CONDITION EC-FLOW-GLOBAL-EXIT.
       D-FLOW-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       D-GLOB SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-GLOB-P.
           DISPLAY "GLOBAL " FS
           PERFORM D-EX-P
           DISPLAY "BACK IN THE GLOBAL ONE".
       D-EX SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-S14GX.
       D-EX-P.
           DISPLAY "BEFORE THE EXIT"
           EXIT PROGRAM
           DISPLAY "AFTER THE EXIT".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "AFTER THE READ"
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM S14GXB.
       END PROGRAM S14GXA.
