      *>--- conformance-case
      *> id: 2014-GR-14_9_17_3-5
      *> rules: [2014-GR-14.9.17.3-5, 2002-GR-14.8.17.3-5,
      *>    GR-14.9.18.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.17.3 GR5 (§2002:14.8.17.3 GR5, §2023:14.9.18.4
      *> GR6): EC-FLOW-GLOBAL-GOBACK is set to exist by a GOBACK within
      *> the range of a GLOBAL declarative where "that USE statement is
      *> specified in the same program as the GOBACK statement".
      *> The READ at the end of the empty file runs the GLOBAL
      *> declarative, which calls GR5SUB. Its GOBACK stands in another
      *> program, so it raises nothing, though checking is on there,
      *> and returns into the declarative.
      *> Fails if the run unit has one flag "in a GLOBAL declarative".
       >>TURN EC-FLOW-GLOBAL-GOBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR5OP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr5op.dat"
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
           DISPLAY "FLOW RAISED".
           STOP RUN.
       D-GLOB SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
       D-GLOB-P.
           DISPLAY "IN-DECL " FS.
           CALL "GR5SUB".
           DISPLAY "BACK-IN-DECL".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           READ F.
           DISPLAY "AFTER-READ " FS.
           CLOSE F.
           STOP RUN.
       END PROGRAM GR5OP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR5SUB.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "IN-SUB".
           GOBACK.
       END PROGRAM GR5SUB.
