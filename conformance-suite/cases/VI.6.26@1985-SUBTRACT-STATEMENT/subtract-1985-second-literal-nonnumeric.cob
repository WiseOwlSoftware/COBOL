      *>--- conformance-case
      *> id: subtract-1985-second-literal-nonnumeric
      *> rules: [1985-SR-VI.6.26.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: subtract-operand-lists-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.3 SR2: "Each literal must be a numeric literal."
      *> The second operand before FROM is a nonnumeric literal. Fails if
      *> only the first operand of the list is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBLST4.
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
<<         SUBTRACT 1 "5" FROM N.
           PERFORM SHOW-P.
           STOP RUN.
       SHOW-P.
           MOVE N TO PN.
           MOVE M TO PM.
           MOVE G TO PG.
           DISPLAY PN PM PG GE.
