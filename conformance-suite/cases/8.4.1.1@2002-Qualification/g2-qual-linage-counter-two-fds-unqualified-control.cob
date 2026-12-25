      *>--- conformance-case
      *> id: g2-qual-linage-counter-two-fds-unqualified-control
      *> rules: [2002-SR-8.4.1.1.2-6, 2002-SR-8.4.1.1-6,
      *>    2014-SR-8.4.1.1.2-8, SR-8.4.2.2.3-8]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of g2-qual-linage-counter-two-fds-unqualified: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2QUAL07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2QL6B1.TXT".
           SELECT F2 ASSIGN TO "G2QL6B2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LINAGE IS 10 LINES.
       01  R1 PIC X(10).
       FD  F2 LINAGE IS 20 LINES.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 99.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1 F2.
           MOVE LINAGE-COUNTER OF F1 TO N.
           CLOSE F1 F2.
           DISPLAY "DONE".
           STOP RUN.
