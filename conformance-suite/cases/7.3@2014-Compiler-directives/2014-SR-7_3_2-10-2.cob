      *>--- conformance-case
      *> id: 2014-SR-7_3_2-10-2
      *> rules: [2014-SR-7.3.2-10, 2002-SR-7.2.2-10, SR-7.3.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-7_3_2-10-2-control
      *> source-format: fixed
      *>---
      *> §2014:7.3.2 SR10 (§2002:7.2.2 SR10, §2023:7.3.3 SR10): "A literal
      *> in a compiler directive shall not be specified as a concatenation
      *> expression, a figurative constant, or a floating-point numeric
      *> literal." The marked IF directive compares with a figurative
      *> constant.
      *> Fails if the DEFINE directive alone checks its literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGALL.
       PROCEDURE DIVISION.
<<     >>IF "A" = ALL "A"
           DISPLAY "X"
       >>END-IF
           STOP RUN.
