      *>--- conformance-case
      *> id: g2-boolean-of-integer-arguments
      *> rules: [2002-AR-15.11.2-1, 2002-AR-15.11.2-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.11.2 1): "Argument-1 shall be a positive integer."
      *> 2): "Argument-2 shall be a positive nonzero integer." Each
      *> is given as a literal, a data item, an arithmetic expression
      *> and an item of a communication description; the value is the
      *> binary representation of argument-1 in argument-2 positions
      *> (§2002:15.11.3 1). 11 is 1011, 11 * 2 + 1 is 10111 and 6 is
      *> 110.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2BOI01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-I PIC S9(4) VALUE 11.
       01 W-L PIC 99 VALUE 10.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           TEXT LENGTH IS IN-LEN
           MESSAGE COUNT IS IN-COUNT.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION BOOLEAN-OF-INTEGER (1 1) = B"1"
               DISPLAY "ONE OK"
           ELSE
               DISPLAY "ONE WRONG"
           END-IF
           IF FUNCTION BOOLEAN-OF-INTEGER (255 8) = B"11111111"
               DISPLAY "LITERALS OK"
           ELSE
               DISPLAY "LITERALS WRONG"
           END-IF
           IF FUNCTION BOOLEAN-OF-INTEGER (W-I W-L) = B"0000001011"
               DISPLAY "ITEMS OK"
           ELSE
               DISPLAY "ITEMS WRONG"
           END-IF
           IF FUNCTION BOOLEAN-OF-INTEGER (W-I * 2 + 1, W-L - 5) =
                  B"10111"
               DISPLAY "EXPRESSIONS OK"
           ELSE
               DISPLAY "EXPRESSIONS WRONG"
           END-IF
           MOVE 6 TO IN-COUNT
           MOVE 4 TO IN-LEN
           IF FUNCTION BOOLEAN-OF-INTEGER (IN-COUNT IN-LEN) = B"0110"
               DISPLAY "CD ITEMS OK"
           ELSE
               DISPLAY "CD ITEMS WRONG"
           END-IF
           STOP RUN.
