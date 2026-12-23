      *>--- conformance-case
      *> id: pb8193_when_phrases
      *> rules: [2002-GR-14.4.2.2-3, 2014-GR-14.5.2.2-3, GR-14.5.3.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      * kb/Work PB8193.
      * The WHEN phrases stand before the period that ends the
      * EVALUATE statement.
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
           EVALUATE A
               WHEN 1 DISPLAY "ONE"
               WHEN OTHER DISPLAY "MANY".
           STOP RUN.
