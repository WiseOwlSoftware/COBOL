      *>--- conformance-case
      *> id: copy_replacing_literal_by_literal
      *> rules: [2002-SR-7.1.2.2-4, 2014-SR-7.2.2.2-4]
      *> accept: [2002, 2014]
      *> files: [G2CPS4.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR4 (§2014:7.2.2.2 SR4): "A concatenation
      *> expression or figurative constant shall not be specified for
      *> literal-1, literal-2, literal-3, or literal-4." Literal-3 and
      *> literal-4 are each one alphanumeric literal, and "W" of the
      *> library text becomes "C". The pair of words, an archaic form,
      *> stands in all three tests, so a report of it is no flag.
      *> The control of g2-copy-literal-3-concatenation-refused and
      *> g2-copy-literal-4-figurative-refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CS40C.
       PROCEDURE DIVISION.
       P1.
<<         COPY G2CPS4 REPLACING "W" BY "C" XQ BY YQ.
           STOP RUN.
