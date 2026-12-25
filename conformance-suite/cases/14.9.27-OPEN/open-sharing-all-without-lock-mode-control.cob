      *>--- conformance-case
      *> id: open-sharing-all-without-lock-mode-control
      *> rules: [2002-SR-14.8.26.2-6, 2014-SR-14.9.26.2-6,
      *>    SR-14.9.27.3-8]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> The control of
      *> open-sharing-all-without-lock-mode:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPSHAL-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opshal.dat".
           SELECT G ASSIGN TO "opshalg.dat"
               LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       FD  G.
       01  S PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SHARING WITH ALL OTHER G.
           DISPLAY "DONE".
           STOP RUN.
