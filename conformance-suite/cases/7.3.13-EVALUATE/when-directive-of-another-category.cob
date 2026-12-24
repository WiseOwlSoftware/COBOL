      *>--- conformance-case
      *> id: when-directive-of-another-category
      *> rules: [SR-7.3.13.3-11, 2014-SR-7.3.10.2-11,
      *>    2002-SR-7.2.10.2-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_directive_each_phrase_on_its_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR11: "All operands of one EVALUATE directive
      *> shall be of the same category." The subject is numeric, the
      *> object on the marked line alphanumeric.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVLINES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE 1 + 1
       >>WHEN 3 THROUGH 4
           DISPLAY "MORE"
<<     >>WHEN "2"
           DISPLAY "TWO"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           STOP RUN.
