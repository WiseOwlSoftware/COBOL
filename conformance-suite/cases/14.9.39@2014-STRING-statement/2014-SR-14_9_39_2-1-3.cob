      *>--- conformance-case
      *> id: 2014-SR-14_9_39_2-1-3
      *> rules: [SR-14.9.43.3-1, 2014-SR-14.9.39.2-1,
      *>    2002-SR-14.8.39.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_39_2-1-control
      *> source-format: fixed
      *>---
      *> §2014:14.9.39.2 SR1: "If any one of literal-1, literal-2,
      *> identifier-1, identifier-2, or identifier-3 is of class
      *> national, then all shall be of class national." Identifier-3
      *> alone is of class national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S063I3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AB,C".
       01 R PIC X(9) VALUE SPACES.
       01 NR PIC N(9).
       01 ND PIC N VALUE N",".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO NR.
<<         STRING A DELIMITED BY SIZE INTO NR.
           DISPLAY R.
           STOP RUN.
