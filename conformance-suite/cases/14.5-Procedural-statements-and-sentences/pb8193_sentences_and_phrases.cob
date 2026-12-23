      *>--- conformance-case
      *> id: pb8193_sentences_and_phrases
      *> rules: [1985-SR-IV.6.4.1.2-p4, 2002-SR-14.4-p6, 2014-SR-14.5-p6, SR-14.5.1-p6,
      *>    1985-GR-IV.4.4.4-1, 2002-GR-14.4.2.2-3, 2014-GR-14.5.2.2-3, GR-14.5.3.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *> portable: unverified
      *>---
      * kb/Work PB8193.
      * A sentence of the one statement CONTINUE, and conditional
      * phrases before the period that ends their statement.
      * 9 + 5 has no place in PIC 9.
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
           CONTINUE.
           ADD A TO B
               ON SIZE ERROR DISPLAY "SIZE".
           ADD 1 TO B
               ON SIZE ERROR DISPLAY "SIZE"
               NOT ON SIZE ERROR DISPLAY "SUM".
           IF A = 9 DISPLAY "NINE"
           ELSE DISPLAY "OTHER".
           STOP RUN.
