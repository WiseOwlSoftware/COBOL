      *>--- conformance-case
      *> id: zero_is_an_integer_in_standard_decimal
      *> rules: [GR-5.5-3, 2014-GR-5.5-3, GR-14.9.39.4-19,
      *>    2014-GR-14.9.35.3-19]
      *> accept: {from: 2014}
      *> requires: [A.3-3, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:5.5 GR3 b) (§2014:5.5 GR3 b): under a standard
      *> arithmetic an integer operand is equal to a standard
      *> intermediate data item "whose content has the unique value
      *> zero or whose decimal fixed-point representation contains only
      *> zeros to the right of the decimal point".
      *> §2023:14.9.39.4 GR19: "If arithmetic-expression-3 does not
      *> evaluate to an integer, the EC-SIZE-ADDRESS exception condition
      *> is set to exist", and the pointer is unchanged.
      *> Z1: 1.50 - 1.5 is zero, of two operands with decimals.
      *> Z2: 1 - 1 is zero. Neither sets the condition, so no line
      *>     NO INTEGER stands before them.
      *> F:  1.50 - 1 is 0.50: the condition exists, and P is unchanged.
      *> W:  1.50 + 0.5 is 2: P goes from B1 to B3.
      *> Fails if zero, which has no digits to look at, is taken for no
      *> integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZEROSDEC.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BUF.
          05 B1 PIC X VALUE "A".
          05 B2 PIC X VALUE "B".
          05 B3 PIC X VALUE "C".
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       01 ONE PIC 9 VALUE 1.
       01 N PIC 9V99 VALUE 1.50.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ADDRESS.
       H1-P.
           DISPLAY "NO INTEGER".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           >>TURN EC-SIZE-ADDRESS CHECKING ON
           SET Q TO ADDRESS OF B1.
           SET P TO ADDRESS OF B1.
           SET P UP BY N - 1.5.
           IF P = Q DISPLAY "Z1 AT-B1" ELSE DISPLAY "Z1 MOVED" END-IF.
           SET P UP BY ONE - 1.
           IF P = Q DISPLAY "Z2 AT-B1" ELSE DISPLAY "Z2 MOVED" END-IF.
           SET P UP BY N - 1.
           IF P = Q DISPLAY "F AT-B1" ELSE DISPLAY "F MOVED" END-IF.
           SET Q TO ADDRESS OF B3.
           SET P UP BY N + 0.5.
           IF P = Q DISPLAY "W AT-B3" ELSE DISPLAY "W ELSEWHERE" END-IF.
           STOP RUN.
