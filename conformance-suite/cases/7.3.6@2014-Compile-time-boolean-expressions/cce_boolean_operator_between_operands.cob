      *>--- conformance-case
      *> id: cce_boolean_operator_between_operands
      *> rules: [2014-SR-7.3.6.1-1, 2002-SR-7.2.6.1-1, SR-7.3.7.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-7_3_6_1-1: the same program with the
      *> operator B-AND between the two boolean literals (§2014:7.3.6.1
      *> SR1). B"1" B-AND B"1" is B"1", so the line is selected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BFC.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF B"1" B-AND B"1" = B"1"
           DISPLAY "ONE"
       >>END-IF
           DISPLAY "END"
           STOP RUN.
