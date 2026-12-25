      *>--- conformance-case
      *> id: 1985-SR-III_2-p142-not-literal-85
      *> rules: [1985-SR-III.2-p142]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-III_2-p142-not-literal-85-control
      *> source-format: fixed
      *>---
      *> §1985:III.2 p142: "Where the term 'integer' appears in the
      *> general formats, integer must be a numeric literal which is an
      *> integer". Format 1 of the OCCURS clause is "OCCURS integer-2
      *> TIMES" (§1985:VI.5.8.2); the marked clause names Y, a numeric
      *> data item with an integer value.
      *> A compiler that takes the initial value of Y for integer-2
      *> fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Y PIC 9 VALUE 3.
       01  T.
<<         05  E PIC X OCCURS Y TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO T.
           DISPLAY E (Y) E (1).
           STOP RUN.
