      *>--- conformance-case
      *> id: pb212-set-index-data-from-literal
      *> rules: [SR-14.9.39.3-3, 2014-SR-14.9.35.2-3,
      *>    2002-SR-14.8.35.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb212-set-index-data-from-literal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.39.3 SR3: "If identifier-1 references a data item of class
      *> index, arithmetic-expression-1 shall not be specified."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB212N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 IXD USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "123" TO T.
           SET IX TO 3.
<<         SET IXD TO 3.
           SET IX TO IXD.
           IF K (IX) = 3 DISPLAY "THREE".
           STOP RUN.
