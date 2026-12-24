      *>--- conformance-case
      *> id: g2-floating-debugging-indicator-on-continuation-line-refused
      *> rules: [2002-SR-6.1.2.1-8]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2-floating-debugging-indicator-on-continuation-line-refused-control
      *> source-format: fixed
      *>---
      *> §2002:6.1.2.1 SR8 - "A floating debugging indicator shall not
      *> be specified on a line that contains a fixed debugging indicator
      *> or a fixed continuation indicator": >>D on a line whose
      *> indicator area holds the fixed continuation indicator '-'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FDI05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A"
<<    -    >>D DISPLAY "D".
           STOP RUN.
