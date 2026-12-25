      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-infinite-operand
      *> rules: [2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2014}
      *> requires: [A.3-3, A.3-17]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED
      *> and D-FLOAT-TO-SDIDI, state it, and the lines below are what
      *> they state for EC-DATA-INCOMPATIBLE of an invalid operation
      *> over infinities in standard-decimal arithmetic:
      *> - the operation gives a quiet NaN: a floating-point receiver
      *>   holds it, a fixed-point one zero, and it is no size error,
      *>   so NOT ON SIZE ERROR runs;
      *> - a relation with it is false, NOT = is true, and neither
      *>   POSITIVE, NEGATIVE nor ZERO holds;
      *> - an infinite value in a fixed-point receiver stores zero
      *>   (A.1 item 70);
      *> - DISPLAY of an infinite function value or a NaN shows the text
      *>   of a floating-point item, Infinity, -Infinity or NaN;
      *> - an argument passed by content lands as the COMPUTE lands it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63I1.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F FLOAT-BINARY-64.
       01 M FLOAT-BINARY-64.
       01 R FLOAT-BINARY-64.
       01 N PIC S9(4)V99 VALUE 7.
       01 Z PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SET CONTENT OF F TO FLOAT-INFINITY
           COMPUTE M = - F
           COMPUTE R N = F - F
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "STORED"
           END-COMPUTE
           DISPLAY R " " N
           MULTIPLY F BY Z GIVING R
           DISPLAY R
           DIVIDE F BY M GIVING R
           DISPLAY R
           MOVE 7 TO N
           COMPUTE N = F + 1
           DISPLAY N
           IF F - F = 0 DISPLAY "EQUAL" ELSE DISPLAY "NOT EQUAL".
           IF F - F NOT = 0 DISPLAY "UNEQUAL" ELSE DISPLAY "WRONG".
           IF F - F < 0 OR F - F > 0 DISPLAY "WRONG"
               ELSE DISPLAY "UNORDERED".
           IF F - F IS ZERO OR F - F IS POSITIVE OR F - F IS NEGATIVE
               DISPLAY "WRONG" ELSE DISPLAY "NO SIGN".
           DISPLAY FUNCTION SUM (F 1)
           DISPLAY FUNCTION MEAN (M 1)
           DISPLAY FUNCTION INTEGER-PART (F)
           DISPLAY FUNCTION RANGE (F F)
           CALL "D14A63I2" AS NESTED USING BY CONTENT F + 1 F - 1
           CALL "D14A63I2" AS NESTED USING BY CONTENT F - F F - F
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63I2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X FLOAT-BINARY-64.
       01 Y PIC S9(4)V99.
       PROCEDURE DIVISION USING X Y.
       SHOW-P.
           DISPLAY X " " Y
           GOBACK.
       END PROGRAM D14A63I2.
       END PROGRAM D14A63I1.
