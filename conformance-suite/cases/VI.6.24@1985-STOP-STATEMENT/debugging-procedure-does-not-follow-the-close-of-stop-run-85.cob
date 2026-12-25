      *>--- conformance-case
      *> id: debugging-procedure-does-not-follow-the-close-of-stop-run-85
      *> rules: [1985-GR-VI.6.24.4-2]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.4 GR2a runs the procedure of USE FOR DEBUGGING ON
      *> file-name-1 "After the execution of any OPEN or CLOSE statement
      *> that references file-name-1". §1985:VI.6.24.4 GR2: STOP RUN
      *> closes the open file and no USE procedure is executed for it.
      *> Fails if a USE PROCEDURE line follows STOP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85STUS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FF ASSIGN TO "P85STUS.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FF.
       01  FR PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FF SECTION.
           USE FOR DEBUGGING ON FF.
       D-FF-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       M SECTION.
       M-P.
           DISPLAY "OPEN".
           OPEN OUTPUT FF.
           MOVE "KKKK" TO FR.
           WRITE FR.
           DISPLAY "CLOSE".
           CLOSE FF.
           DISPLAY "OPEN".
           OPEN INPUT FF.
           DISPLAY "STOP".
           STOP RUN.
