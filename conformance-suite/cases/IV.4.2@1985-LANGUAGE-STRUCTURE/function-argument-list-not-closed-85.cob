      *>--- conformance-case
      *> id: function-argument-list-not-closed-85
      *> rules: [1985-SR-IV.4.2.1-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: function-argument-list-not-closed-85-control
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.1 SR4: "Except in pseudo-text, parentheses may
      *> appear only in balanced pairs of left and right parentheses
      *> delimiting subscripts, a list of function arguments, reference
      *> modifiers, arithmetic expressions, or conditions." The argument
      *> list of FUNCTION REVERSE has no right parenthesis. Fails if the
      *> reader of the list ends it at the word TO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FARGNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(4) VALUE "12.5".
       01  S PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE FUNCTION REVERSE (X TO S.
           DISPLAY S.
           STOP RUN.
