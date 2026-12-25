      *>--- conformance-case
      *> id: GR-14_9_18_4-6
      *> rules: [GR-14.9.18.4-6, 2014-GR-14.9.17.3-5,
      *>    2002-GR-14.8.17.3-5]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.4 GR6 (§2014:14.9.17.3 GR5, §2002:14.8.17.3 GR5):
      *> the condition EC-FLOW-GLOBAL-GOBACK is that of a declarative
      *> "whose USE statement contains the GLOBAL phrase". This one has
      *> no GLOBAL phrase, so its GOBACK returns to the caller with
      *> checking on. Fails if a GOBACK in any declarative raises it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBP"
           DISPLAY "BACK IN MAIN"
           STOP RUN.
       END PROGRAM MAINP.
       >>TURN EC-SIZE EC-FLOW-GLOBAL-GOBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "IN DECLARATIVE"
           GOBACK.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           COMPUTE X = X + 1
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM SUBP.
