      *>--- conformance-case
      *> id: null-address-as-argument-of-length
      *> rules: [SR-8.4.3.10.3-1, 2014-SR-8.4.2.10.2-1,
      *>    2002-SR-8.4.2.10.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: item_as_argument_of_length
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.10.2 SR1 (§2014:8.4.2.10.2 SR1, §2023:8.4.3.10.3
      *> SR1 a): NULL may be an argument "in a program-prototype format
      *> CALL statement, a function-prototype format function
      *> activation, or a method invocation". LENGTH is an intrinsic
      *> function, whose activation is of no function-prototype format,
      *> and COMPUTE is none of the other places the rule names.
      *> Fails if NULL is admitted as the argument of every function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NULLLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(4) VALUE "ABCD".
       01  N PIC 9(4) VALUE 0.
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE N = FUNCTION LENGTH (NULL)
           MOVE N TO N-E
           DISPLAY "[" N-E "]" X
           STOP RUN.
