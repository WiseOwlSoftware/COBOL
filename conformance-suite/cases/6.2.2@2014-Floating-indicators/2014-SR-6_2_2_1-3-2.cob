      *>--- conformance-case
      *> id: 2014-SR-6_2_2_1-3-2
      *> rules: [2014-SR-6.2.2.1-3, 2014-SR-6.3.4-p7, 2002-SR-6.1.2.1-3,
      *>    2002-SR-6.2.4-p7, SR-6.2.3.2-3, SR-6.3.5-p6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: literal-continuation-indicator-on-one-line-control
      *> source-format: fixed
      *>---
      *> §2014:6.2.2.1 SR3 (§2002:6.1.2.1 SR3, §2023:6.2.3.2 SR3): "All
      *> the characters forming a multiple-character floating indicator
      *> shall be specified on the same line." The literal continuation
      *> indicator is a quotation symbol and a hyphen. The quotation
      *> symbol ends the marked line, and the hyphen stands on the next
      *> one, which the fixed continuation indicator joins to it.
      *> Fails if the lines are joined first and the indicator is
      *> looked for afterwards: ABCD is displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPL3.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY "AB"
      -    -
           "CD".
           STOP RUN.
