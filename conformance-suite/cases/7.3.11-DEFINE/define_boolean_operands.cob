      *>--- conformance-case
      *> id: define_boolean_operands
      *> rules: [SR-7.3.7.2-1, SR-7.3.11.3-4, FMT-7.3.11.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.11.3 SR4 and §2023:7.3.7.2 SR1: both operands are
      *> boolean literals. The control of
      *> l1c06-define-boolean-numeric-operand.
      *> Fails if the directive is refused or takes the first operand
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTBO.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE BX AS B"1" B-AND B"0"
       >>IF BX = B"0"
           DISPLAY "ZERO"
       >>ELSE
           DISPLAY "NOT ZERO"
       >>END-IF
           STOP RUN.
