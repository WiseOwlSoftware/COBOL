      *>--- conformance-case
      *> id: float_underflow_under_standard_binary_arithmetic
      *> rules: [2014-GR-14.7.4-L3.6]
      *> accept: [2014]
      *> requires: [A.3-2, A.3-17, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.7.4 GRL3.6: "if standard-binary or standard-decimal
      *> arithmetic is in effect, and the result of the arithmetic
      *> statement is a value nearer to zero than permitted for the
      *> associated resultant data item, the EC-SIZE-TRUNCATION
      *> exception condition is set to exist"; the NOT SIZE ERROR phrase
      *> is ignored.
      *> 1.0E-60 is nearer to zero than the least binary32 value, about
      *> 1.4E-45, and well inside the range of a standard-binary
      *> intermediate data item. The declarative runs and B keeps 1.
      *> Fails if the rule is applied under STANDARD-DECIMAL alone: B
      *> then takes zero and no exception exists.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031SBT.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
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
