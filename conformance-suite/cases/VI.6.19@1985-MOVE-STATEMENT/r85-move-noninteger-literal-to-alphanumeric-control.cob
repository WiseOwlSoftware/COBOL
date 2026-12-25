      *>--- conformance-case
      *> id: r85-move-noninteger-literal-to-alphanumeric-control
      *> rules: [1985-GR-VI.6.19.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-move-noninteger-literal-to-alphanumeric:
      *> the literal is an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MDXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3).
       PROCEDURE DIVISION.
       P1.
           MOVE 15 TO X.
           DISPLAY "[" X "]".
           STOP RUN.
