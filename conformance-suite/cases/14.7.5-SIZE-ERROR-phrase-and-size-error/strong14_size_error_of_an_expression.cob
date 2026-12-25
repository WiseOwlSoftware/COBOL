      *>--- conformance-case
      *> id: strong14_size_error_of_an_expression
      *> rules: [GR-14.7.5-p1, 2014-GR-14.7.4-p1, 2002-GR-14.6.4-p1,
      *>    2014-GR-14.7.4-L3.2, 2002-GR-14.6.4-L3.2,
      *>    2002-GR-14.5.12.1.5-T14.105, 2014-GR-14.6.12.1.5-T14.116,
      *>    GR-14.6.13.1.6-T13.141]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.7.5 (§2014:14.7.4, §2002:14.6.4): the size error
      *> condition may occur as a result of an arithmetic statement "or
      *> of the evaluation of an arithmetic expression", and a TURN
      *> directive enables its checking. Without the SIZE ERROR phrase,
      *> "if the divisor in a divide operation or the DIVIDE statement
      *> is zero, the EC-SIZE-ZERO-DIVIDE exception condition is set to
      *> exist". The zero divisor is met in a DIVIDE statement, in the
      *> expression of a COMPUTE, in a condition and in a subject of
      *> EVALUATE. A compiler that checks the arithmetic statements
      *> alone would print one or two conditions, not four.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SZEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       01 R PIC 9 VALUE 7.
       01 RE PIC X.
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
           DIVIDE Z INTO R
           DISPLAY "AFTER THE DIVIDE"
           COMPUTE R = 5 / Z
           DISPLAY "AFTER THE COMPUTE"
           IF 5 / Z > 1 DISPLAY "TRUE" ELSE DISPLAY "FALSE" END-IF
           DISPLAY "AFTER THE IF"
           EVALUATE 5 / Z
               WHEN 1 DISPLAY "ONE"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           DISPLAY "AFTER THE EVALUATE"
           MOVE R TO RE
           DISPLAY RE
           STOP RUN.
