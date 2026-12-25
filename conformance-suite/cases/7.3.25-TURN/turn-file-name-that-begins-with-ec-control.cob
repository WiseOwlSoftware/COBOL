      *>--- conformance-case
      *> id: turn-file-name-that-begins-with-ec-control
      *> rules: [SR-7.3.25.3-1, 2014-SR-7.3.20.2-1, 2002-SR-7.2.19.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of turn-file-name-that-begins-with-ec: the same
      *> program with another file-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNECFK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "ecf1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
       >>TURN EC-I-O F1 CHECKING ON
           DISPLAY "DONE"
           STOP RUN.
