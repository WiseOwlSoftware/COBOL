      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-22
      *> rules: [SR-13.18.63.3-27, 2014-SR-13.18.63.2-22,
      *>    2002-SR-13.16.61.2-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_63_2-22-ok
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR22: "The value of literal-4 shall not be
      *> equal to the value of any occurrence of literal-2."
      *> (§2002:13.16.61.2 SR19 and §2023:13.18.63.3 SR27 say the
      *> same.)
      *> Literal-4 is 2, the second literal-2. A compiler that compares
      *> it with the first literal-2 only accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4322A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
<<        88 C VALUE 1 2 WHEN SET TO FALSE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
