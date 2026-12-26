      *>--- conformance-case
      *> id: item_as_argument_of_length
      *> rules: [SR-8.4.3.10.3-1, 2014-SR-8.4.2.10.2-1,
      *>    2002-SR-8.4.2.10.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of null-address-as-argument-of-length: the argument
      *> is a data item of 4 characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NULLLENC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(4) VALUE "ABCD".
       01  N PIC 9(4) VALUE 0.
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION LENGTH (X)
           MOVE N TO N-E
           DISPLAY "[" N-E "]" X
           STOP RUN.
