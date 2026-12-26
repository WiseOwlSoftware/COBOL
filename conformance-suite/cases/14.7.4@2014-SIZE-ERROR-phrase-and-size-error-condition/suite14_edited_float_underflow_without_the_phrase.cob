      *>--- conformance-case
      *> id: suite14_edited_float_underflow_without_the_phrase
      *> rules: [2014-GR-14.7.4-L3.5, 2014-GR-14.7.4-4]
      *> accept: [2014]
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.7.4 (without the SIZE ERROR phrase) 5): "if the
      *> result of the arithmetic statement is a value nearer to zero
      *> than permitted for the associated resultant data item, and
      *> that data item is a floating-point numeric-edited data item
      *> ... the EC-SIZE-TRUNCATION exception condition is set to
      *> exist". The exponent of E has one digit, so no value of E but
      *> zero is as near to zero as 1.0E-15. A compiler that stores
      *> zero there prints AFTER without the exception-name.
      *> X is neither of the two: a fixed-point item, under native
      *> arithmetic. The rule does not name it, so 0.001 sets no
      *> condition and X is 0.00. A compiler that raises
      *> EC-SIZE-TRUNCATION for each result that is nearer to zero
      *> than the item holds shows the exception-name again.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14EFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC +9.99E+9.
       01 X PIC 9V99 VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           COMPUTE E = 2.5E-5
           DISPLAY E
           COMPUTE E = 1.0E-15
           DISPLAY "AFTER " E
           COMPUTE X = 0.001
           IF X = 0
               DISPLAY "X IS ZERO"
           ELSE
               DISPLAY "X IS NOT ZERO"
           END-IF
           STOP RUN.
