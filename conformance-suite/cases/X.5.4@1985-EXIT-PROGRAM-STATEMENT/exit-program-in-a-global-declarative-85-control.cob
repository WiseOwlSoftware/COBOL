      *>--- conformance-case
      *> id: exit-program-in-a-global-declarative-85-control
      *> rules: [1985-SR-X.5.4.3-2, 1985-GR-X.5.4.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of exit-program-in-a-global-declarative-85: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EPGDMC.
       PROCEDURE DIVISION.
       M-P.
           CALL "EPGDS".
           DISPLAY "BACK".
           STOP RUN.
       END PROGRAM EPGDMC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EPGDS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "EPGDS.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "DECLARATIVE " FS.
       EX-P.
           EXIT.
       END DECLARATIVES.
       M SECTION.
       S-P.
           OPEN OUTPUT F1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM EPGDS.
