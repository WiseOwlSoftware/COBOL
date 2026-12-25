      *>--- conformance-case
      *> id: pb5073-index-name-declared-twice-85
      *> rules: [1985-SR-VI.5.8.3-14]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the index-name IX of ELT and that of ELU"}
      *> control: pb5073-index-name-declared-twice-85-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR14: "Index-name-1 must be a unique word
      *> within the program." IX is the index-name of two tables.
      *> From 2002 an index-name may be qualified, and such a program
      *> is legal.
      *> Fails if the compiler compares an index-name with the
      *> data-names only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5073X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAB.
<<         05  ELT PIC X OCCURS 3 TIMES INDEXED BY IX.
<<         05  ELU PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
