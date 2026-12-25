      *>--- conformance-case
      *> id: pb212-set-numeric-from-literal
      *> rules: [SR-14.9.39.3-4, 2014-SR-14.9.35.2-4,
      *>    2002-SR-14.8.35.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb212-set-numeric-from-literal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.39.3 SR4: "If identifier-1 references a numeric data item,
      *> index-name-2 shall be specified." A literal is arithmetic-
      *> expression-1, not index-name-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB212N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 3.
<<         SET N TO 3.
           IF N = 3 DISPLAY "THREE".
           STOP RUN.
