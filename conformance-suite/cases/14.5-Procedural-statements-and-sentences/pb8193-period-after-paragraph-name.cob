      *>--- conformance-case
      *> id: pb8193-period-after-paragraph-name
      *> rules: [1985-SR-IV.6.4.1.2-p4, 2002-SR-14.4-p6, 2014-SR-14.5-p6, SR-14.5.1-p6]
      *> source-format: fixed
      *>---
      * kb/Work PB8193.
      * A period alone after the paragraph-name.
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
           .
           DISPLAY C.
           STOP RUN.
