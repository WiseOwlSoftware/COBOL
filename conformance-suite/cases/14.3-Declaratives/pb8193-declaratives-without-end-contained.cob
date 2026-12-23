      *>--- conformance-case
      *> id: pb8193-declaratives-without-end-contained
      *> rules: [1985-SR-IV.6.4.1.1-p1, 2002-SR-14.2-p1, 2014-SR-14.3-p1, SR-14.3-p1]
      *> source-format: fixed
      *>---
      * kb/Work PB8193.
      * The END DECLARATIVES is missing before a contained program.
      * The control is pb8193_declaratives_ended.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB8193F".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       01 B PIC 9 VALUE 5.
       01 C PIC X VALUE "C".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D-P.
           DISPLAY "D".
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY C.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       O-P.
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM MAINP.
