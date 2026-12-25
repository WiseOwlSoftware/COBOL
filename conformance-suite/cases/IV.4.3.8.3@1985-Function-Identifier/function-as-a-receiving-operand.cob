      *>--- conformance-case
      *> id: function-as-a-receiving-operand
      *> rules: [1985-SR-IV.4.3.8.3.3-3, 1985-GR-III.2-p124]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85],
      *>    why: "syntax rule 3 of the function-identifier prohibits the
      *>    reference, as the glossary entry of identifier announces"}
      *> control: function-as-a-receiving-operand-control
      *>---
      *> §1985:IV.4.3.8.3.3 SR3: a function-identifier stands where an
      *> identifier is permitted, except "As a receiving operand of any
      *> statement". §1985:III.2 p124: "The rules for 'identifier'
      *> associated with general formats may, however, specifically
      *> prohibit reference to functions". The receiving operand of the
      *> marked MOVE is a function-identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNRECV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 X PIC X(3) VALUE SPACE.
       01 N PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE "xyz" TO FUNCTION UPPER-CASE(A)
           DISPLAY "OK".
           STOP RUN.
