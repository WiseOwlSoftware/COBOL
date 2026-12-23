      *>--- conformance-case
      *> id: pb8193-not-size-error-after-period
      *> rules: [1985-GR-IV.4.4.4-1, 2002-GR-14.4.2.2-3, 2014-GR-14.5.2.2-3, GR-14.5.3.3-3]
      *> source-format: fixed
      *>---
      * kb/Work PB8193.
      * The period ended the ADD statement: NOT ON SIZE ERROR begins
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
           ADD A TO B ON SIZE ERROR DISPLAY "S".
               NOT ON SIZE ERROR DISPLAY "N".
           STOP RUN.
