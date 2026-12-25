      *>--- conformance-case
      *> id: free-second-operand-not-pointer
      *> rules: [2002-SR-14.8.14.2-1, 2014-SR-14.9.14.2-1,
      *>    SR-14.9.15.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: free-non-pointer-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.15.3 SR1 (§2014:14.9.14.2 SR1, §2002:14.8.14.2
      *> SR1): "The data item referenced by data-name-1 shall be of
      *> category data-pointer." FREE takes a list of data-name-1. The
      *> first, P, is a data-pointer and the second, W, is
      *> alphanumeric. Fails if the marked line is accepted in
      *> silence, as by a compiler that checks the first operand only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FREESEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 W PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
<<         FREE P W.
           STOP RUN.
