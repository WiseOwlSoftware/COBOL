      *>--- conformance-case
      *> id: all-literal-of-digits-for-a-numeric-literal-85
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-IV_4_2_2_2_3-L3_1-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.3: "If the literal is restricted to a numeric
      *> literal, the only figurative constant permitted is ZERO". The
      *> operand of ADD is restricted so (§1985:VI.6.6.3 SR2). ALL "1"
      *> is a figurative constant whose characters are digits: a
      *> compiler that judges it by its characters takes it as a number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609ALLF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       P1.
<<         ADD ALL "1" TO X.
           IF X = 5 DISPLAY "OK".
           STOP RUN.
