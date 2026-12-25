      *>--- conformance-case
      *> id: g2-floating-debugging-indicator-after-text-refused
      *> rules: [2002-SR-6.1.2.1-7]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2-floating-debugging-indicator-after-text-refused-control
      *> source-format: fixed
      *>---
      *> §2002:6.1.2.1 SR7 - "A floating debugging indicator may be
      *> preceded on a line only by zero or more space characters": a
      *> DISPLAY statement stands before it on the marked line. The
      *> indicator is obsolete at 2002, so the control marks the line of
      *> its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FDI03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       P1.
<<         DISPLAY "A" >>D DISPLAY "B".
           STOP RUN.
