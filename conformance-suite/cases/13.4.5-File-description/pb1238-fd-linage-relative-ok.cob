      *>--- conformance-case
      *> id: pb1238-fd-linage-relative-ok
      *> rules: [2002-SR-13.3.4.2-6, 2014-SR-13.4.4.2-6, SR-13.4.5.3-7,
      *>    SR-13.4.5.3-5, 2014-FMT-13.4.4.1, 2014-SR-13.4.4.2-4,
      *>    1985-SR-X.4.2.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb1238-fd-linage-relative:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1238NL-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1238NL-C.dat" ORGANIZATION RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
