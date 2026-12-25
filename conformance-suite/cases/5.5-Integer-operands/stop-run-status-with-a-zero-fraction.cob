      *>--- conformance-case
      *> id: stop-run-status-with-a-zero-fraction
      *> rules: [SR-5.5-2, 2014-SR-5.5-2, 2002-SR-5.4-2,
      *>    SR-14.9.42.3-3, 2014-SR-14.9.38.2-3, 2002-SR-14.8.38.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb169-status-non-integer-numeric-literal-control
      *> source-format: fixed
      *>---
      *> §2023:5.5 SR2 (§2014:5.5 SR2, §2002:5.4 SR2): where a syntax
      *> rule asks for an integer, "if that operand is a literal, it
      *> shall be an integer literal". §2023:14.9.42.3 SR3: "If
      *> literal-1 is numeric, it shall be an integer."
      *> The literal of the marked line has a decimal point, so it is
      *> no integer literal (§2023:8.3.3.3.2: "An integer literal is a
      *> fixed-point numeric literal that contains no decimal point"),
      *> though its value is a whole number.
      *> Fails if the value of the literal is tested and not its form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPONEZ.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE".
<<         STOP RUN WITH NORMAL STATUS 1.0.
