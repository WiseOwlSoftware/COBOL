      *>--- conformance-case
      *> id: numeric-edited-value-literal-control
      *> rules: [SR-13.18.63.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of numeric-edited-value-digit-truncation,
      *> numeric-edited-value-decimal-truncation,
      *> numeric-edited-value-sign-truncation and
      *> fixed-edited-value-of-a-floating-literal: the same program
      *> without the violation. §2023:13.18.63.3 SR6: the fixed-point
      *> literal is converted by the rules of MOVE and loses no digit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALEDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 NE1 PIC ZZ9.99 VALUE 12.5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY NE1.
           STOP RUN.
