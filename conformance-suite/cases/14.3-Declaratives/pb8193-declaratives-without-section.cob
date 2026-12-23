      *>--- conformance-case
      *> id: pb8193-declaratives-without-section
      *> rules: [1985-SR-IV.6.4.1.1-p1, 2002-SR-14.2-p1, 2014-SR-14.3-p1, SR-14.3-p1]
      *> source-format: fixed
      *>---
      * kb/Work PB8193.
      * The general format prints one or more sections between the two
      * pairs of keywords.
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
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           STOP RUN.
