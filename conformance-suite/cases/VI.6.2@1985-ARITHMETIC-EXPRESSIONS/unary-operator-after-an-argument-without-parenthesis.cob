      *>--- conformance-case
      *> id: unary-operator-after-an-argument-without-parenthesis
      *> rules: [1985-SR-VI.6.2.3-4]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: unary-operator-after-an-argument-without-parenthesis-control
      *>---
      *> §1985:VI.6.2.3 SR4: a unary operator that is the first operator
      *> of an arithmetic expression "must be immediately preceded by a
      *> left parenthesis if that arithmetic expression immediately
      *> follows an identifier or another arithmetic expression". The
      *> two arguments of MOD are 7 and + 2; without the parenthesis the
      *> text holds one argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGUNA85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         COMPUTE R = FUNCTION MOD (7 + 2).
           DISPLAY R.
           STOP RUN.
