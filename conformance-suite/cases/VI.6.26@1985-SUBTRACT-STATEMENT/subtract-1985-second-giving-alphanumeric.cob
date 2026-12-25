      *>--- conformance-case
      *> id: subtract-1985-second-giving-alphanumeric
      *> rules: [1985-SR-VI.6.26.3-1,
      *>    2002-SR-14.8.40.2-4, 2014-SR-14.9.40.2-4,
      *>    SR-14.9.44.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: subtract-operand-lists-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.3 SR1: "each identifier following the word GIVING
      *> must refer to either an elementary numeric item or an elementary
      *> numeric edited item". XA, the second one, is alphanumeric. Fails
      *> if only the first identifier after GIVING is checked.
      *> §2023:14.9.44.3 SR4: "Identifier-3 shall reference a numeric data
      *> item or a numeric-edited data item." (§2014:14.9.40.2 and
      *> §2002:14.8.40.2 likewise.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBLST3.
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
<<         SUBTRACT 1 FROM 20 GIVING G XA.
           PERFORM SHOW-P.
           SUBTRACT 1 5 FROM N.
           PERFORM SHOW-P.
           STOP RUN.
       SHOW-P.
           MOVE N TO PN.
           MOVE M TO PM.
           MOVE G TO PG.
           DISPLAY PN PM PG GE.
