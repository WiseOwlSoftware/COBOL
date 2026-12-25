      *>--- conformance-case
      *> id: pb5924-continuation-literal-area-a-85
      *> rules: [1985-SR-IV.7.2.2-p2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-continuation-quote-85
      *>---
      *> §1985:IV.7.2.2 p2: "Area A of a continuation line must be
      *> blank." In the marked line, which continues the literal, the
      *> quotation mark stands in area A.
      *> Fails if the quotation mark is looked for from the first
      *> position of area A on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTAL.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXYZ
<<    - "END".
           STOP RUN.
