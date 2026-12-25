      *>--- conformance-case
      *> id: g2-floating-debugging-indicator-on-fixed-debugging-line-refused
      *> rules: [2002-SR-6.1.2.1-8]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2-floating-debugging-indicator-on-fixed-debugging-line-refused-control
      *> source-format: fixed
      *>---
      *> §2002:6.1.2.1 SR8 - "A floating debugging indicator shall not
      *> be specified on a line that contains a fixed debugging
      *> indicator": the indicator area of the marked line holds the
      *> fixed debugging indicator D. The control marks a line with the
      *> fixed indicator alone, because debugging lines are obsolete at
      *> 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FDI04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       P1.
<<    D>>D DISPLAY "D".
           STOP RUN.
