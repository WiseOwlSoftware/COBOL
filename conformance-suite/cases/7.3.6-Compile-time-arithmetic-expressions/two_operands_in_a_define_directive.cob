      *>--- conformance-case
      *> id: two_operands_in_a_define_directive
      *> rules: [SR-7.3.6.2-1, 2014-SR-7.3.5.1-1, 2002-SR-7.2.5.1-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of two-operators-in-a-define-directive: 2 + 3 is 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTTWOPK.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 2 + 3
       >>IF V = 5
           DISPLAY "FIVE"
       >>END-IF
           STOP RUN.
