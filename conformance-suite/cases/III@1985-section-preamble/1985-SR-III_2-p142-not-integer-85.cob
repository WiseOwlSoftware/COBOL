      *>--- conformance-case
      *> id: 1985-SR-III_2-p142-not-integer-85
      *> rules: [1985-SR-III.2-p142]
      *> flag: {kind: syntax, at: [85]}
      *> control: integers_in_occurs_and_perform
      *> source-format: fixed
      *>---
      *> §1985:III.2 p142: "Where the term 'integer' appears in the
      *> general formats, integer must be a numeric literal which is an
      *> integer". The marked OCCURS clause, "OCCURS integer-2 TIMES"
      *> (§1985:VI.5.8.2), has a literal with a decimal place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTEGERS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
<<        05 E PIC X OCCURS 2.5 TIMES.
       01 X PIC 9V9 VALUE 1.2.
       01 Y PIC 9 VALUE 3.
       01 CNT PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO E (1).
           MOVE "B" TO E (2).
           PERFORM COUNT-IT Y TIMES.
           DISPLAY T.
           IF CNT = 3 DISPLAY "THREE".
           STOP RUN.
       COUNT-IT.
           ADD 1 TO CNT.
