      *>--- conformance-case
      *> id: suite02_size_error_condition_names
      *> rules: [2002-GR-14.6.4-L3.3, 2002-GR-14.6.4-L3.4,
      *>    2002-GR-14.5.12.1.5-T14.102, 2002-GR-14.5.12.1.2-1,
      *>    2002-GR-14.5.12.1.5-T14.104]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.6.4: "If the size error condition exists and a SIZE
      *> ERROR phrase is not specified: ... 3) if the absolute value of
      *> the result of an arithmetic statement exceeds the largest
      *> value that may be contained in the associated resultant data
      *> item, the EC-SIZE-TRUNCATION exception condition is set to
      *> exist, 4) if an arithmetic operation on a standard
      *> intermediate data item would cause the new value to be outside
      *> of the allowed range", EC-SIZE-OVERFLOW or EC-SIZE-UNDERFLOW;
      *> "If a NOT SIZE ERROR phrase is specified, it is ignored." The
      *> range is 10 ** -999 to about 10 ** 1000 (§2002:8.8.1.3.1.1).
      *> The product of two values of 10 ** 600 is above it, that of
      *> two values of 10 ** -600 below it. In both the quotient that
      *> follows would fit, so a compiler that checks the final result
      *> alone raises nothing.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SECN.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99 VALUE 99.
       01 TEN PIC 99 VALUE 10.
       01 TENTH PIC V9 VALUE .1.
       01 E PIC 999 VALUE 600.
       01 W PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-P.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "RESULT TOO LARGE FOR ITS ITEM"
           ADD 1 TO X
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR"
           END-ADD.
           DISPLAY "PRODUCT ABOVE THE RANGE"
           COMPUTE W = TEN ** E * TEN ** E / TEN ** E / TEN ** E
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR"
           END-COMPUTE.
           DISPLAY "PRODUCT BELOW THE RANGE"
           COMPUTE W = TENTH ** E * TENTH ** E / TENTH ** E / TENTH ** E
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR"
           END-COMPUTE.
           DISPLAY "DONE"
           STOP RUN.
