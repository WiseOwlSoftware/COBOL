      *>--- conformance-case
      *> id: g2-floating-debugging-indicator-after-text-refused-control
      *> rules: [2002-SR-6.1.2.1-7]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of g2-floating-debugging-indicator-after-text-refused:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FDI03K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A"
       >>D DISPLAY "B".
           STOP RUN.
