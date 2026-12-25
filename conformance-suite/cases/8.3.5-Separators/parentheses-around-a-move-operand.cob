      *>--- conformance-case
      *> id: parentheses-around-a-move-operand
      *> rules: [1985-SR-IV.4.2.1-4, 2002-SR-8.3.2-4, 2014-SR-8.3.2-4,
      *>    SR-8.3.5-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: parentheses-around-a-move-operand-control
      *>---
      *> §2023:8.3.5 SR4: "parentheses may appear only in balanced pairs
      *> of left and right parentheses delimiting subscripts, a list of
      *> function or method arguments, a reference modifier, arithmetic
      *> or boolean expressions, or conditions". The operand of a MOVE
      *> statement is an identifier or a literal and none of these.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARMOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE (A) TO B.
           DISPLAY "OK".
           STOP RUN.
