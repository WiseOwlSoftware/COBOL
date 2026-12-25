      *>--- conformance-case
      *> id: function_arguments_compared_with_32_digits
      *> rules: [2014-GR-8.8.1.3.1.3.4-1]
      *> accept: [2014]
      *> requires: [A.3-10, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.1.3.4 item 1: a standard intermediate data
      *> item is rounded to 31 digits "When a standard intermediate
      *> data item is compared except when the comparison is among
      *> the arguments of an intrinsic function, in which case it
      *> shall not be rounded and all 32 digits shall be used."
      *> 1 / K has 32 threes, the literal 31. Among the arguments of
      *> ORD-MAX the quotient is the greater, so the function gives
      *> 2; rounded, the two are equal and it gives 1. In the
      *> condition the quotient is rounded and equal to the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDTRU.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 3.
       01 R PIC 9.
       01 R-E PIC X.
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION ORD-MAX (
               .3333333333333333333333333333333
               1 / K) TO R
           MOVE R TO R-E
           DISPLAY "ORD-MAX " R-E
           IF 1 / K = .3333333333333333333333333333333
               DISPLAY "EQUAL IN A CONDITION"
           ELSE
               DISPLAY "UNEQUAL IN A CONDITION"
           END-IF
           STOP RUN.
