      *>--- conformance-case
      *> id: cce_compilation_variable_operand
      *> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.2 SR1 a): the operand C-N is a compilation
      *> variable with the value 1, which stands for that literal
      *> (§2023:7.3.11.4 GR1). The rule is the same in 2014 and 2002.
      *> The control of cce-data-name-operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCENAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE C-N AS 1
       >>IF C-N = 1
           DISPLAY "ONE"
       >>END-IF
           IF W-N = 1
               DISPLAY "ITEM"
           END-IF
           STOP RUN.
