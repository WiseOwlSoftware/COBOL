      *>--- conformance-case
      *> id: suite14_float_underflow_ignores_not_size_error
      *> rules: [2014-GR-14.7.4-5, 2014-GR-14.7.4-L3.6]
      *> accept: [2014]
      *> requires: [2014-A.3-3, 2014-A.3-11, 2014-A.3-40, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:14.7.4 GRL3.6: "the EC-SIZE-TRUNCATION exception
      *> condition is set to exist"
      *> §2014:14.7.4 GRL3.6: "If a NOT SIZE ERROR phrase is specified,
      *> it is ignored."
      *> 1.0E-60 is nearer to zero than the least binary32 value, about
      *> 1.4E-45. With no SIZE ERROR phrase EC-SIZE-TRUNCATION exists
      *> and its declarative runs, the NOT ON SIZE ERROR phrase is
      *> ignored and the resultant keeps 1.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1648Z2B.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE FLOAT-BINARY-32.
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
           MOVE 1 TO B
           COMPUTE B = 1.0E-60
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR"
           END-COMPUTE
           IF B = 1 DISPLAY "KEPT" ELSE DISPLAY "CHANGED" END-IF
           STOP RUN.
