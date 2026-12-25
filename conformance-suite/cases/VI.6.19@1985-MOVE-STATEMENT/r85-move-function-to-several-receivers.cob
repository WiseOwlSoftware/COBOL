      *>--- conformance-case
      *> id: r85-move-function-to-several-receivers
      *> rules: [1985-GR-VI.6.19.4-2]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.19.4 GR2: "If identifier-1 is reference modified,
      *> subscripted, or is a function-identifier, the reference
      *> modifier, subscript, or function-identifier is evaluated only
      *> once, immediately before data is moved to the first of the
      *> receiving operands."
      *> The first receiver X is the argument of the function. The
      *> function is evaluated before X changes and not again for Y,
      *> which would then get "ABC".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MVFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "ABC".
       01  Y PIC X(3) VALUE "???".
       PROCEDURE DIVISION.
       P1.
           MOVE FUNCTION REVERSE (X) TO X Y.
           DISPLAY X " " Y.
           STOP RUN.
