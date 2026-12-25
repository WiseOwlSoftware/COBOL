      *>--- conformance-case
      *> id: open-sharing-all-second-file-without-lock-mode
      *> rules: [2002-SR-14.8.26.2-6, 2014-SR-14.9.26.2-6,
      *>    SR-14.9.27.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: open-sharing-all-two-files-with-lock-mode
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.2 SR6, of an OPEN statement with the ALL phrase:
      *> "the LOCK MODE clause shall be specified in the file control
      *> entry for file-name-1". §2014:14.9.26.2 SR6 and §2023:14.9.27.3
      *> SR8 are the same.
      *> The entry of F has the clause, and the entry of G, the second
      *> file-name-1, does not. Fails if only the first file-name of an
      *> OPEN statement is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPSH2F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opsh2f.dat"
               LOCK MODE IS MANUAL.
           SELECT G ASSIGN TO "opsh2g.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       FD  G.
       01  S PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         OPEN OUTPUT SHARING WITH ALL OTHER F G.
           CLOSE F G.
           DISPLAY "DONE".
           STOP RUN.
