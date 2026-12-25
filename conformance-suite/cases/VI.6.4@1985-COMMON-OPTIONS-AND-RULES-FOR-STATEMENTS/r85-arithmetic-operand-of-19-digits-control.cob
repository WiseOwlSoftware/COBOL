      *>--- conformance-case
      *> id: r85-arithmetic-operand-of-19-digits-control
      *> rules: [1985-SR-VI.6.4.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-arithmetic-operand-of-19-digits: the
      *> literal has 18 digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85O19DC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  A PIC 9(18) VALUE 0.
       01  X PIC X(18).
       PROCEDURE DIVISION.
       P1.
           MULTIPLY 123456789012345678 BY N GIVING A.
           MOVE A TO X.
           DISPLAY X.
           STOP RUN.
