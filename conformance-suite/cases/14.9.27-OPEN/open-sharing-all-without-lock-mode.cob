      *>--- conformance-case
      *> id: open-sharing-all-without-lock-mode
      *> rules: [2002-SR-14.8.26.2-6, 2014-SR-14.9.26.2-6,
      *>    SR-14.9.27.3-8]
      *> requires: [A.4.7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: open-sharing-all-without-lock-mode-control
      *>---
      *> The leg of §2002:14.8.26.2 SR6, §2014:14.9.26.2 SR6,
      *> §2023:14.9.27.3 SR8: the ALL phrase is specified on the OPEN
      *> statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPSHAL.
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
<<         OPEN OUTPUT SHARING WITH ALL OTHER F.
           DISPLAY "DONE".
           STOP RUN.
