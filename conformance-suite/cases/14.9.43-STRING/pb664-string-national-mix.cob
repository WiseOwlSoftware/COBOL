      *>--- conformance-case
      *> id: pb664-string-national-mix
      *> rules: [SR-14.9.43.3-1, 2014-SR-14.9.39.2-1,
      *>    2002-SR-14.8.39.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb664-string-national-mix-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR1: "If any one of literal-1, literal-2,
      *> identifier-1, identifier-2, or identifier-3 is of class
      *> national, then all shall be of class national." Identifier-1
      *> is of class national and identifier-3 is alphanumeric (kb/Work
      *> PB664).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB664NEGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NN PIC N(2) VALUE N"AB".
       01 XX PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO XX
<<         STRING NN DELIMITED BY SIZE INTO XX
           DISPLAY "DONE"
           STOP RUN.
