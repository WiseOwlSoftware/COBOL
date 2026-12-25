      *>--- conformance-case
      *> id: g2-copy-literal-3-concatenation-refused
      *> rules: [2002-SR-7.1.2.2-4, 2014-SR-7.2.2.2-4]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: copy_replacing_literal_by_literal
      *> files: [G2CPS4.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR4 (§2014:7.2.2.2 SR4): "A concatenation
      *> expression or figurative constant shall not be specified for
      *> literal-1, literal-2, literal-3, or literal-4." The marked line
      *> writes a concatenation expression as literal-3.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CS407.
       PROCEDURE DIVISION.
       P1.
<<         COPY G2CPS4 REPLACING "W" & "A" BY "C" XQ BY YQ.
           STOP RUN.
