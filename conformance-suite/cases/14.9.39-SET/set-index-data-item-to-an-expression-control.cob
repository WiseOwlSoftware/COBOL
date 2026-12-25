      *>--- conformance-case
      *> id: set-index-data-item-to-an-expression-control
      *> rules: [SR-14.9.39.3-3, 2014-SR-14.9.35.2-3,
      *>    2002-SR-14.8.35.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-index-data-item-to-an-expression: the sender is
      *> an index-name.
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
           SET IXD TO IX.
           SET IX TO 1.
           SET IX TO IXD.
           IF K (IX) = 3 DISPLAY "THREE".
           STOP RUN.
