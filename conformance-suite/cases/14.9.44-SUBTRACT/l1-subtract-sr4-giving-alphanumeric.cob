      *>--- conformance-case
      *> id: l1-subtract-sr4-giving-alphanumeric
      *> rules: [SR-14.9.44.3-4, 2014-SR-14.9.40.2-4,
      *>     2002-SR-14.8.40.2-4, 1985-SR-VI.6.26.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: subtract-operand-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.44.3 SR4: "Identifier-3 shall reference a numeric
      *> data item or a numeric-edited data item." The marked line
      *> breaks it: identifier-3 is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SBSR4N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XN PIC 9(4) VALUE 12.
       01 XA PIC X(4) VALUE "0012".
       01 N PIC 9(4) VALUE 50.
       01 M PIC 9(4) VALUE 20.
       01 NE PIC ZZZ9.
       01 G PIC 9(4).
       01 GE PIC ZZZ9 VALUE ZERO.
       01 XG PIC X(4).
       01 PN PIC Z9.
       01 PG PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT XN FROM N.
           SUBTRACT 1 FROM M GIVING G.
           SUBTRACT 1 FROM N.
           SUBTRACT 12 FROM N.
           SUBTRACT 1 FROM 20 GIVING G.
<<         SUBTRACT 1 FROM 20 GIVING XG.
           MOVE N TO PN.
           MOVE G TO PG.
           DISPLAY PN " " PG " " GE.
           STOP RUN.
