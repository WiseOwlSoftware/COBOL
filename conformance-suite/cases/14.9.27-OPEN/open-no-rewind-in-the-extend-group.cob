      *>--- conformance-case
      *> id: open-no-rewind-in-the-extend-group
      *> rules: [2002-SR-14.8.26.2-5, 2014-SR-14.9.26.2-5,
      *>    SR-14.9.27.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: open-no-rewind-in-the-input-group
      *> requires: [A.3-33, A.3-34]
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.2 SR5: "The NO REWIND phrase may be specified
      *> only when the INPUT or OUTPUT phrase is specified."
      *> §2014:14.9.26.2 SR5 and §2023:14.9.27.3 SR6 are the same.
      *> The statement has two groups. The first has the INPUT phrase,
      *> but NO REWIND stands in the second, which has EXTEND. Fails if
      *> the open mode of the first group is taken for the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNRG2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opnrgf.dat" FILE STATUS IS SF.
           SELECT G ASSIGN TO "opnrgg.dat" FILE STATUS IS SG.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       FD  G.
       01  S PIC X(4).
       WORKING-STORAGE SECTION.
       01  SF PIC XX.
       01  SG PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F G.
           CLOSE F G.
<<         OPEN INPUT F EXTEND G WITH NO REWIND.
           DISPLAY "INPUT " SF.
           DISPLAY "EXTEND " SG.
           CLOSE F G.
           STOP RUN.
