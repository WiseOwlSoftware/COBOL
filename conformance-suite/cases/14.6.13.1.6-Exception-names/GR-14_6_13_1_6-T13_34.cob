      *>--- conformance-case
      *> id: GR-14_6_13_1_6-T13_34
      *> rules: [GR-14.6.13.1.6-T13.34]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.6 (GR-14.6.13.1.6-T13.34): "EC-FLOW-GLOBAL-
      *> GOBACK | Fatal | GOBACK in a global declarative"
      *> A GOBACK out of a GLOBAL declarative sets the fatal
      *> condition: its declarative runs and the run ends before NOT
      *> REACHED and BACK IN MAIN. The global declarative runs for the
      *> at end condition (I-O status 10) of a file that holds no
      *> record. Fails if the GOBACK returns: BACK IN MAIN prints and
      *> CAUGHT does not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN18-F2.
       PROCEDURE DIVISION.
           CALL "SUB18-F2"
           DISPLAY "BACK IN MAIN"
           STOP RUN.
       END PROGRAM MAIN18-F2.
       >>TURN EC-FLOW-GLOBAL-GOBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB18-F2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "GLB18.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1-P.
           DISPLAY "IN GLOBAL DECL"
           PERFORM D2-P.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D2-P.
           DISPLAY "LEAVING"
           GOBACK.
       D3 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-GLOBAL-GOBACK.
       D3-P.
           DISPLAY "CAUGHT GLOBAL-GOBACK".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "START"
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM SUB18-F2.
