      *>--- conformance-case
      *> id: open-sharing-all-two-files-with-lock-mode
      *> rules: [2002-SR-14.8.26.2-6, 2014-SR-14.9.26.2-6,
      *>    SR-14.9.27.3-8]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> The control of open-sharing-all-second-file-without-lock-mode:
      *> the entry of G has the LOCK MODE clause too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPSH2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opsh2f.dat"
               LOCK MODE IS MANUAL.
           SELECT G ASSIGN TO "opsh2g.dat"
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       FD  G.
       01  S PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SHARING WITH ALL OTHER F G.
           CLOSE F G.
           DISPLAY "DONE".
           STOP RUN.
