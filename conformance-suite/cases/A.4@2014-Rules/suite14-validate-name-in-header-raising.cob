      *>--- conformance-case
      *> id: suite14-validate-name-in-header-raising
      *> rules: [2014-DOC-A.4.13-10, DOC-A.4.14-10]
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:A.4.13 item 10: "EC-VALIDATE exception conditions in the
      *> RAISING phrase of the EXIT and GOBACK statements"
      *> The procedure division header names EC-VALIDATE-FORMAT; only
      *> EC-USER exception-names and those of some other groups may be
      *> written there.
       >>TURN EC-VALIDATE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9SV0NT.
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
           CALL "W9SV0NT2"
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM W9SV0NT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9SV0NT2.
       PROCEDURE DIVISION RAISING EC-VALIDATE-FORMAT.
       MAIN-P.
           GOBACK.
       END PROGRAM W9SV0NT2.
