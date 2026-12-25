      *>--- conformance-case
      *> id: r85-move-noninteger-literal-to-alphanumeric
      *> rules: [1985-GR-VI.6.19.4-3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-move-noninteger-literal-to-alphanumeric-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.19.4 GR3c: "A noninteger numeric literal or a
      *> noninteger numeric data item must not be moved to an
      *> alphanumeric or alphanumeric edited data item."
      *> A noninteger literal is moved to an alphanumeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3).
       PROCEDURE DIVISION.
       P1.
<<         MOVE 1.5 TO X.
           DISPLAY "[" X "]".
           STOP RUN.
