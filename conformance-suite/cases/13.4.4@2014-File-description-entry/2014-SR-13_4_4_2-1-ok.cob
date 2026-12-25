      *>--- conformance-case
      *> id: 2014-SR-13_4_4_2-1-ok
      *> rules: [2002-SR-13.3.4.2-1, 2014-SR-13.4.4.2-1,
      *>    SR-13.4.5.3-1, 1985-SR-VII.2.3.3-2, 1985-SR-VIII.2.3.3-2,
      *>    1985-SR-IX.2.3.3-2, SR-12.4.5.2-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_4_4_2-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DFD-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DFDF1.dat".
           SELECT F9 ASSIGN TO "DFDF9.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
       FD F9.
       01 F9-REC PIC X(4).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RAN".
           STOP RUN.
