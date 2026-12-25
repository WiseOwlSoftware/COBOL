      *>--- conformance-case
      *> id: r85-picture-lowercase-currency-symbol-control
      *> rules: [1985-SR-VI.5.9.3-3, 1985-GR-VI.5.9.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-lowercase-currency-symbol: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85LOWFC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC FF9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
