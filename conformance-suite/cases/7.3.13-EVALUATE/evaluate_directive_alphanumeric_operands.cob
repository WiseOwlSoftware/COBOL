      *>--- conformance-case
      *> id: evaluate_directive_alphanumeric_operands
      *> rules: [SR-7.3.13.3-12, 2014-SR-7.3.10.2-12,
      *>    2002-SR-7.2.10.2-12, 2002-FMT-7.2.10.1, FMT-7.3.13.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR12: only an EVALUATE directive without THROUGH
      *> may have operands that are not numeric. Here all are
      *> alphanumeric.
      *> The control of when-directive-through-alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALNUM.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE "B"
       >>WHEN "A"
           DISPLAY "A"
       >>WHEN "B"
           DISPLAY "B"
       >>END-EVALUATE
           STOP RUN.
