*>--- conformance-case
*> id: pb1231-constant-direct-cycle
*> rules: [2002-SR-13.9.2-5, 2014-SR-13.10.2-5, SR-13.10.3-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1231-constant-direct-cycle-ok
*> source-format: free
*>---
      *> kb/Work PB1231 - 13.10.3 SR5: "Neither the value of literal-1 nor the value of any of the literals in
      *> arithmetic-expression-1 shall be dependent, directly or indirectly, upon the value of constant-name-1".
      *> J's expression names J itself: the DIRECT dependence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1231DCY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 J CONSTANT AS J + 1.  *> <<
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
