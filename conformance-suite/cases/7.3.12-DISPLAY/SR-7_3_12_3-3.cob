      *>--- conformance-case
      *> id: SR-7_3_12_3-3
      *> rules: [SR-7.3.12.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.12.3 SR3 with §2023:7.3.7.2 SR1: the operands of the
      *> boolean expression are boolean literals.
      *> The control of display-directive-boolean-numeric-operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEXP.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DISPLAY B"1" B-AND B"0"
           DISPLAY "DONE"
           STOP RUN.
