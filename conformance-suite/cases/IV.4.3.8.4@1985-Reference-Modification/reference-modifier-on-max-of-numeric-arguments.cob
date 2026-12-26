      *>--- conformance-case
      *> id: reference-modifier-on-max-of-numeric-arguments
      *> rules: [1985-SR-IV.4.3.8.4.3-5,
      *>    1985-SR-IV.4.3.8.3.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: reference-modifier-on-max-of-numeric-arguments-control
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.4.3 SR5: "The function referenced by
      *> function-name-1 and its arguments, if any, must be an
      *> alphanumeric function." The type of MAX is that of its
      *> arguments: with numeric ones it is no alphanumeric
      *> function. Fails if the function-name alone is looked at,
      *> since MAX may be an alphanumeric function, as it is in the
      *> control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133MAXF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 1.
       01  X PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE FUNCTION MAX (N 1) (1:1) TO X.
           DISPLAY X.
           STOP RUN.
