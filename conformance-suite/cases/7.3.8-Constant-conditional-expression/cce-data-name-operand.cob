      *>--- conformance-case
      *> id: cce-data-name-operand
      *> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cce_compilation_variable_operand
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.2 SR1 a): "A relation condition in which both
      *> operands are literals, arithmetic expressions containing only
      *> literal terms, or boolean expressions containing only literal
      *> terms." W-N is the name of a data item. No DEFINE directive
      *> names it, so it stands for no literal. The rule is the same in
      *> 2014 and 2002.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler for which an unknown name is zero, empty or false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCENAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE C-N AS 1
<<     >>IF W-N = 1
           DISPLAY "ONE"
       >>END-IF
           IF W-N = 1
               DISPLAY "ITEM"
           END-IF
           STOP RUN.
