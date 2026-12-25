      *>--- conformance-case
      *> id: reference-modifier-on-a-numeric-function-that-is-moved
      *> rules: [1985-SR-IV.4.3.8.4.3-5, 1985-SR-IV.4.3.8.3.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control:
      *>    reference-modifier-on-a-numeric-function-that-is-moved-control
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.4.3 SR5: "The function referenced by
      *> function-name-1 and its arguments, if any, must be an
      *> alphanumeric function." INTEGER is an integer function.
      *> A compiler that lets every function be reference-modified
      *> takes the result for an alphanumeric item (GR5), which MOVE
      *> may send, and fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNRMMN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "abc".
       01  N PIC 9(3) VALUE 1.
       01  X PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE FUNCTION INTEGER (N) (1:1) TO X.
           DISPLAY X.
           STOP RUN.
