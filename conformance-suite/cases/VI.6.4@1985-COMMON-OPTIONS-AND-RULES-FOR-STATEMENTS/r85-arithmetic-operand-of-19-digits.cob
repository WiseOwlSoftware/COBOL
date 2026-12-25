      *>--- conformance-case
      *> id: r85-arithmetic-operand-of-19-digits
      *> rules: [1985-SR-VI.6.4.4-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-arithmetic-operand-of-19-digits-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.4 rule 2: "The maximum size of each operand is 18
      *> decimal digits."
      *> The literal has 19 digits. It is no part of the composite of
      *> operands of a MULTIPLY statement, which is the superimposition
      *> of the receiving data items alone (§1985:VI.6.20.3 SR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85O19D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  A PIC 9(18) VALUE 0.
       01  X PIC X(18).
       PROCEDURE DIVISION.
       P1.
<<         MULTIPLY 1234567890123456789 BY N GIVING A.
           MOVE A TO X.
           DISPLAY X.
           STOP RUN.
