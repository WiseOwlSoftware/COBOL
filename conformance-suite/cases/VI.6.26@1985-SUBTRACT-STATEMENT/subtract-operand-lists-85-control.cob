      *>--- conformance-case
      *> id: subtract-operand-lists-85-control
      *> rules: [1985-SR-VI.6.26.3-1, 1985-SR-VI.6.26.3-2,
      *>    2002-SR-14.8.40.2-2, 2014-SR-14.9.40.2-2,
      *>    SR-14.9.44.3-2, 2002-SR-14.8.40.2-4,
      *>    2014-SR-14.9.40.2-4, SR-14.9.44.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of the tests in which a later operand of a list is of
      *> another category: lists of operands that SR1 and SR2 of
      *> §1985:VI.6.26.3 permit. 50 - (1 + 20) is 29; 29 - 1 is 28 and
      *> 20 - 1 is 19; 20 - 1 is 19, in G and in GE; 28 - (1 + 5) is 22.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBLSTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 50.
       01  M PIC 9(4) VALUE 20.
       01  G PIC 9(4) VALUE 0.
       01  GE PIC ZZZ9.
       01  NE PIC ZZZ9.
       01  XA PIC X(4) VALUE "0012".
       01  PN PIC ZZZ9.
       01  PM PIC ZZZ9.
       01  PG PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO GE.
           MOVE 0 TO NE.
           SUBTRACT 1 M FROM N.
           PERFORM SHOW-P.
           SUBTRACT 1 FROM N M.
           PERFORM SHOW-P.
           SUBTRACT 1 FROM 20 GIVING G GE.
           PERFORM SHOW-P.
           SUBTRACT 1 5 FROM N.
           PERFORM SHOW-P.
           STOP RUN.
       SHOW-P.
           MOVE N TO PN.
           MOVE M TO PM.
           MOVE G TO PG.
           DISPLAY PN PM PG GE.
