      *>--- conformance-case
      *> id: g2-floating-debugging-indicator-on-fixed-debugging-line-refused-control
      *> rules: [2002-SR-6.1.2.1-8]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of g2-floating-debugging-indicator-on-fixed-debugging-line-refused:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FDI04K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       P1.
      D    DISPLAY "D".
           STOP RUN.
