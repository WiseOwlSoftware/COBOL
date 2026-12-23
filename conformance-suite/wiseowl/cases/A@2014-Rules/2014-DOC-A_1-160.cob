      *>--- conformance-case
      *> id: 2014-DOC-A_1-160
      *> rules: [2014-DOC-A.1-160]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.7.4 case 6: the size error condition exists "if standard
      *> arithmetic is specified for the source unit or the implementor
      *> defines that the range of values allowed for the intermediate data
      *> item is to be checked". The determination (A.1 item 179 of 2023,
      *> shared by 2014-DOC-A.1-160): it is checked under native arithmetic.
      *>  B holds the largest value of a 16-byte binary item, so B + 1 leaves
      *> the scaled intermediate; F * F = 1.0E-600 is a nonzero value the
      *> binary64 intermediate rounds to zero.
      *>  With checking on and no SIZE ERROR phrase the condition is
      *> EC-SIZE-OVERFLOW and EC-SIZE-UNDERFLOW, the declarative runs and
      *> RESUME goes on; the phrase takes the condition where there is one.
      *> A compiler that did not check would print only the AFTER lines.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A1160.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC S9(19) USAGE COMP-5.
       01 F USAGE FLOAT-LONG VALUE 1.0E-300.
       01 X USAGE FLOAT-LONG VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D1-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(B) TO B
           ADD 1 TO B
           DISPLAY "AFTER 1"
           ADD 1 TO B ON SIZE ERROR DISPLAY "SIZE 1" END-ADD
           COMPUTE X = F * F
           DISPLAY "AFTER 2"
           COMPUTE X = F * F * 1.0E300
               ON SIZE ERROR DISPLAY "SIZE 2"
           END-COMPUTE
           STOP RUN.
