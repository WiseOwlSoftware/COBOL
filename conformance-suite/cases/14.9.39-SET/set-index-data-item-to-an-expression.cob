      *>--- conformance-case
      *> id: set-index-data-item-to-an-expression
      *> rules: [SR-14.9.39.3-3, 2014-SR-14.9.35.2-3,
      *>    2002-SR-14.8.35.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-index-data-item-to-an-expression-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR3 (§2014:14.9.35.2 SR3, §2002:14.8.35.2
      *> SR3): "If identifier-1 references a data item of class index,
      *> arithmetic-expression-1 shall not be specified." IXD is an
      *> index data item, and the sender of the marked statement is an
      *> expression with a data item. Fails if only a literal is
      *> refused as the sender.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIXDE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 IXD USAGE INDEX.
       01 M PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "123" TO T.
           SET IX TO M.
           SET IX UP BY 1.
<<         SET IXD TO M + 1.
           SET IX TO 1.
           SET IX TO IXD.
           IF K (IX) = 3 DISPLAY "THREE".
           STOP RUN.
