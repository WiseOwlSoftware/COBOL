      *>--- conformance-case
      *> id: reference-modifier-on-max-of-numeric-arguments-control
      *> rules: [1985-SR-IV.4.3.8.4.3-5,
      *>    1985-SR-IV.4.3.8.3.3-2]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> The control of
      *> reference-modifier-on-max-of-numeric-arguments: the
      *> arguments of MAX are alphanumeric, and so is the function.
      *> Its value is "bc", whose first character is b. The two
      *> arguments are equal: no collating sequence matters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133MAXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 1.
       01  X PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION MAX ("bc" "bc") (1:1) TO X.
           DISPLAY X.
           STOP RUN.
