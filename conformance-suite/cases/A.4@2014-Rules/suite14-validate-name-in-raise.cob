      *>--- conformance-case
      *> id: suite14-validate-name-in-raise
      *> rules: [2014-DOC-A.4.13-10, DOC-A.4.14-10]
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:A.4.13 item 10: "EC-VALIDATE exception conditions in the
      *> RAISING phrase of the EXIT and GOBACK statements"
      *> RAISE names the level-2 exception-name EC-VALIDATE.
       >>TURN EC-VALIDATE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WUSH5L7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION
           EC-VALIDATE.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           CALL "WUSH5L72"
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM WUSH5L7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WUSH5L72.
       PROCEDURE DIVISION.
       MAIN-P.
           RAISE EXCEPTION EC-VALIDATE.
       END PROGRAM WUSH5L72.
