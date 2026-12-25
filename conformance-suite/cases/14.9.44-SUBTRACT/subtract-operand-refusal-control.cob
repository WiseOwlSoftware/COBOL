      *>--- conformance-case
      *> id: subtract-operand-refusal-control
      *> rules: [SR-14.9.44.3-2, 2014-SR-14.9.40.2-2,
      *>     2002-SR-14.8.40.2-2, SR-14.9.44.3-3, 2014-SR-14.9.40.2-3,
      *>     2002-SR-14.8.40.2-3, SR-14.9.44.3-4, 2014-SR-14.9.40.2-4,
      *>     2002-SR-14.8.40.2-4, 1985-SR-VI.6.26.3-1,
      *>     1985-SR-VI.6.26.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The legal twin of the refused SUBTRACT operand forms: numeric
      *> identifier-1 and identifier-2, numeric literal-1 and
      *> literal-2, and a numeric-edited identifier-3 (ISO 14.9.44.3
      *> SR2 to SR4). N is 50 - 12 - 1 - 12 = 25; G is 20 - 1 = 19; GE
      *> is 19 edited by ZZZ9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4SUBOK.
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
           SUBTRACT XN FROM 20 GIVING G.
           SUBTRACT 1 12 FROM 20 GIVING G.
           SUBTRACT 1 FROM 20 GIVING G.
           SUBTRACT 1 FROM 20 GIVING GE.
           MOVE N TO PN.
           MOVE G TO PG.
           DISPLAY PN " " PG " " GE.
           STOP RUN.
