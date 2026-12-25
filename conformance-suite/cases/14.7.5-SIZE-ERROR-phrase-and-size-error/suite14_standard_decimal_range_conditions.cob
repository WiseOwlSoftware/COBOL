      *>--- conformance-case
      *> id: suite14_standard_decimal_range_conditions
      *> rules: [GR-14.7.5-L3.3, 2014-GR-14.7.4-L3.3, GR-14.7.5-7]
      *> accept: {from: 2014}
      *> requires: [A.3-3, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.7.4 GRL3.3: "the applicable EC-SIZE exception
      *> condition, either EC-SIZE-OVERFLOW or EC-SIZE-UNDERFLOW, is set
      *> to exist"
      *> 10 ** 8000 is above and 10 ** -8000 below the range of the
      *> standard-decimal intermediate data item (about 10 ** 6145 and
      *> 10 ** -6176). Without a SIZE ERROR phrase the exception
      *> conditions exist and the declarative runs; NOT ON SIZE ERROR is
      *> ignored and the resultant keeps 7. 10 ** 4000 / 10 ** 4000
      *> stays in the range and gives 1.
      *> 10 ** 4000 * 0 has a value of zero: the condition asks for a
      *> "new nonzero value", so no exception condition exists and R is
      *> zero. A compiler that takes the zero for an underflow displays
      *> EC-SIZE-UNDERFLOW and leaves the 1.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1SZMKU4.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4) VALUE 7.
       01 E PIC 9(4)/.
       01 T PIC 9(4) VALUE 4000.
       01 Z PIC 9 VALUE 0.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY ST
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           COMPUTE R = 10 ** T * 10 ** T / 10 ** T / 10 ** T
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR"
           END-COMPUTE
           COMPUTE R = 1 / 10 ** T / 10 ** T * 10 ** T
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR"
           END-COMPUTE
           MOVE R TO E
           DISPLAY E
           COMPUTE R = 10 ** T / 10 ** T
           MOVE R TO E
           DISPLAY E
           COMPUTE R = 10 ** T * Z
           MOVE R TO E
           DISPLAY E
           STOP RUN.
