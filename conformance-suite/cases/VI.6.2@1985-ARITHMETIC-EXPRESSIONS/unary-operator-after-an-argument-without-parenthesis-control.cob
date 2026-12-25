      *>--- conformance-case
      *> id: unary-operator-after-an-argument-without-parenthesis-control
      *> rules: [1985-SR-VI.6.2.3-4]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of
      *> unary-operator-after-an-argument-without-parenthesis: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGUNA85-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (7 (+ 2)).
           DISPLAY R.
           STOP RUN.
