      *>--- conformance-case
      *> id: second-index-name-not-unique
      *> rules: [1985-SR-VI.5.8.3-14]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the data-name IY and the index-name IY"}
      *> control: second-index-name-not-unique-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR14: "Index-name-1 must be a unique word
      *> within the program." The format repeats index-name-1. IX is
      *> unique; IY, the second index-name of the phrase, is a
      *> data-name too.
      *> Fails if only the first index-name of the phrase is compared
      *> with the other words of the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXNSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  IY PIC 9.
       01  TAB.
<<         05  ELT PIC X OCCURS 3 TIMES INDEXED BY IX IY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
