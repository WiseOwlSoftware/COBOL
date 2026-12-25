      *>--- conformance-case
      *> id: l1c11-select-not-first-control
      *> rules: [SR-12.4.5.2-1, 2014-SR-12.4.4.2-1, 2002-SR-12.3.4.2-1,
      *>    1985-SR-VII.2.3.3-1, 1985-SR-VIII.2.3.3-1,
      *>    1985-SR-IX.2.3.3-1, 1985-SR-XIII.2.3.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of l1c11-select-not-first:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C11N1K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-OUT ASSIGN TO "L1C11N1K.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F-OUT.
       01 OUT-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-OUT.
           CLOSE F-OUT.
           STOP RUN.
