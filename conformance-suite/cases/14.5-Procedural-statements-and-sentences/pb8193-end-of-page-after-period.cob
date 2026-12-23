      *>--- conformance-case
      *> id: pb8193-end-of-page-after-period
      *> rules: [1985-GR-IV.4.4.4-1, 2002-GR-14.4.2.2-3, 2014-GR-14.5.2.2-3, GR-14.5.3.3-3]
      *> source-format: fixed
      *>---
      * kb/Work PB8193.
      * The period ended the WRITE statement: AT END-OF-PAGE begins
      * no statement.
      * The control is pb8193_sentences_and_phrases.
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
       MAIN-P.
           OPEN OUTPUT F.
           WRITE R AFTER ADVANCING 1 LINE.
               AT END-OF-PAGE DISPLAY "E".
           STOP RUN.
