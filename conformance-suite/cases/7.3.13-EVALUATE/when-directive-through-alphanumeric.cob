      *>--- conformance-case
      *> id: when-directive-through-alphanumeric
      *> rules: [SR-7.3.13.3-12, 2014-SR-7.3.10.2-12,
      *>    2002-SR-7.2.10.2-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_directive_alphanumeric_operands
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR12: "If the THROUGH phrase is specified, all
      *> selection subjects and selection objects shall be of category
      *> numeric." Here they are alphanumeric.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALNUM.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE "B"
<<     >>WHEN "A" THROUGH "C"
           DISPLAY "A"
       >>WHEN "B"
           DISPLAY "B"
       >>END-EVALUATE
           STOP RUN.
