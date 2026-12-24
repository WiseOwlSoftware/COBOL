      *>--- conformance-case
      *> id: suite14-validate-name-in-goback-raising
      *> rules: [2014-DOC-A.4.13-10, DOC-A.4.14-10]
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:A.4.13 item 10: "EC-VALIDATE exception conditions in the
      *> RAISING phrase of the EXIT and GOBACK statements"
      *> GOBACK RAISING names the level-2 exception-name EC-VALIDATE.
       >>TURN EC-VALIDATE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WIWYPEE.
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
           CALL "WIWYPEE2"
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM WIWYPEE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WIWYPEE2.
       PROCEDURE DIVISION.
       MAIN-P.
           GOBACK RAISING EXCEPTION EC-VALIDATE.
       END PROGRAM WIWYPEE2.
