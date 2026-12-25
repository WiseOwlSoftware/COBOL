      *>--- conformance-case
      *> id: g2-floating-debugging-indicator-on-continuation-line-refused
      *> rules: [2002-SR-6.1.2.1-8]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2-floating-debugging-indicator-on-continuation-line-refused-control
      *> source-format: fixed
      *>---
      *> §2002:6.1.2.1 SR8 - "A floating debugging indicator shall not
      *> be specified on a line that contains": the indicator area of
      *> the marked line holds the fixed continuation indicator. The
      *> continued line ends with a whole character-string, so the text
      *> is right but for the two indicators. The control marks a
      *> floating indicator without the other, because debugging
      *> indicators are obsolete at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FDI05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       P1.
           IF 5 = FUNCTION ABS(
<<    -    >>D 5) DISPLAY "D".
           STOP RUN.
