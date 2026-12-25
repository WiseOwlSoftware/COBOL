      *>--- conformance-case
      *> id: constant-literals-of-each-other
      *> rules: [2002-SR-13.9.2-5, 2014-SR-13.10.2-5, SR-13.10.3-5]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the
      *>    entries of K1 and K2: each has the value of the other"}
      *> control: constant-literals-of-each-other-ok
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR5 (§2014:13.10.2 SR5 and §2002:13.9.2 SR5 the
      *> same): the value of literal-1 shall not be "dependent,
      *> directly or indirectly, upon the value of constant-name-1".
      *> Literal-1 of K1 is a concatenation expression with K2, whose
      *> value has K1 in it. Fails if the pair is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BCE0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  K1 CONSTANT AS "A" & K2.
<<     01  K2 CONSTANT AS "B" & K1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
