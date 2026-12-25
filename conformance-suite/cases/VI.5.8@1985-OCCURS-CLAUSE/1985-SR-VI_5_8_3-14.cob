      *>--- conformance-case
      *> id: 1985-SR-VI_5_8_3-14
      *> rules: [1985-SR-VI.5.8.3-14]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the data-name IX and the index-name IX"}
      *> control: 1985-SR-VI_5_8_3-14-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR14: "Index-name-1 must be a unique word
      *> within the program." The word IX is a data-name too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBIF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  IX PIC 9.
       01  TAB.
<<         05  ELT PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
