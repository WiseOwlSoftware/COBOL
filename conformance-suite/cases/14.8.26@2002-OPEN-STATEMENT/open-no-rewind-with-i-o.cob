      *>--- conformance-case
      *> id: open-no-rewind-with-i-o
      *> rules: [2002-SR-14.8.26.2-5, 2014-SR-14.9.26.2-5,
      *>    SR-14.9.27.3-6]
      *> requires: [A.3-32, A.3-33]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: open-no-rewind-with-i-o-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.2 SR5: "The NO REWIND phrase may be specified
      *> only when the INPUT or OUTPUT phrase is specified."
      *> (§2014:14.9.26.2 SR5 and §2023:14.9.27.3 SR6 the same.) The
      *> marked statement has the I-O phrase.
      *> Fails if the phrase is refused for EXTEND alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNRIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opnrio.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
<<         OPEN I-O F WITH NO REWIND.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
