      *>--- conformance-case
      *> id: 1985-SR-III_2-p275-other-header-85
      *> rules: [1985-SR-III.2-p275]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-III_2-p213
      *> source-format: fixed
      *>---
      *> §1985:III.2 p275: "The permissible section headers in the
      *> Environment Division are:" CONFIGURATION SECTION and
      *> INPUT-OUTPUT SECTION. The marked line has the header of another
      *> section, one no division has.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P213HDR.
       AUTHOR. A COMMENT ENTRY.
       INSTALLATION. A COMMENT ENTRY.
       DATE-WRITTEN. 21 NOV 2026.
       DATE-COMPILED. ANYTHING.
       SECURITY. NONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
<<     SELECTION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       SPECIAL-NAMES. DECIMAL-POINT IS COMMA.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P213.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  N PIC 9V9 VALUE 1,5.
       PROCEDURE DIVISION.
       P-MAIN.
           OPEN OUTPUT F.
           MOVE "ABCD" TO R.
           WRITE R.
           CLOSE F.
           IF N = 1,5
               DISPLAY "P213 OK"
           ELSE
               DISPLAY "P213 FAIL".
           STOP RUN.
