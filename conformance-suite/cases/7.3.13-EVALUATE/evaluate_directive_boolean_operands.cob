      *>--- conformance-case
      *> id: evaluate_directive_boolean_operands
      *> rules: [SR-7.3.13.3-15, 2014-SR-7.3.10.2-15,
      *>    2002-SR-7.2.10.2-15, FMT-7.3.13.2, 2002-GR-7.2.10.3-4,
      *>    2014-GR-7.3.10.3-4, GR-7.3.13.4-4, 2002-SR-7.2.10.2-11,
      *>    2014-SR-7.3.10.2-11, SR-7.3.13.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR15 with §2023:7.3.7.2 SR1: all operands of the
      *> boolean expressions are boolean literals.
      *> The control of numeric-operand-in-a-boolean-subject,
      *> numeric-operand-in-a-boolean-object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVBOOL.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE B"1" B-AND B"1"
       >>WHEN B"0"
           DISPLAY "ZERO"
       >>WHEN B"1" B-OR B"0"
           DISPLAY "ONE"
       >>END-EVALUATE
           STOP RUN.
