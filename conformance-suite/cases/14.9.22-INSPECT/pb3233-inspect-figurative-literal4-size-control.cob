      *>--- conformance-case
      *> id: pb3233-inspect-figurative-literal4-size-control
      *> rules: [SR-14.9.22.3-9, 2014-SR-14.9.21.2-9,
      *>    2002-SR-14.8.21.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb3233-inspect-figurative-literal4-size: the
      *> same program with a literal-5 of one character, the size of
      *> SPACE as literal-4 (SR3, "an implicit one character data
      *> item").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG3233C4C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(6) VALUE "A B C ".
       PROCEDURE DIVISION.
           INSPECT Y CONVERTING SPACE TO "Q".
           DISPLAY Y.
           STOP RUN.
