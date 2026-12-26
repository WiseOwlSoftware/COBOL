*>--- conformance-case
*> id: pb9853_subscript_of_the_argument
*> rules: [GR-8.4.2.3.4-2, RV-15.50.4-2, RV-15.50.4-3]
*> accept: {from: 2002}
*> source-format: free
*> requires: [A.3-46, A.4.12]
*>---
*> "Unless otherwise specified, item identification is done for an
*> identifier as the first step in the evaluation of that identifier"
*> (§2023:14.6.4), and one of its steps is the evaluation of the
*> subscripts. No rule of LENGTH or BYTE-LENGTH exempts argument-1, so a
*> subscript greater than the number of occurrences sets EC-BOUND-SUBSCRIPT
*> (§2023:8.4.2.3.4 GR2) although every occurrence has the same length.
*> DERIVATION. Subscript 2 of three: TE is two characters, TN has three
*> national positions, and a row of two characters and three national
*> ones takes eight positions of one byte. Subscript 4: the condition exists, the
*> declarative runs, and the statement gives L no value, so L keeps 99.
*> WHY IT CAN FAIL. A length taken from the description alone gives L
*> the values of the first part again in the second.
PROGRAM-ID. PB9853.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I PIC 9 VALUE 2.
01 L PIC Z9.
01 T.
   05 ROW OCCURS 3.
      10 TE PIC X(2).
      10 TN PIC N(3).
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
D1P.
    DISPLAY "CONDITION " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
P1.
>>TURN EC-BOUND-SUBSCRIPT CHECKING ON
    PERFORM SHOW-P.
    MOVE 4 TO I.
    PERFORM SHOW-P.
    STOP RUN.
SHOW-P.
    MOVE 99 TO L.
    MOVE FUNCTION LENGTH(TE(I)) TO L.
    DISPLAY "1 " L.
    MOVE 99 TO L.
    MOVE FUNCTION LENGTH(TN(I)) TO L.
    DISPLAY "2 " L.
    MOVE 99 TO L.
    COMPUTE L = FUNCTION LENGTH(ROW(I)) + 1.
    DISPLAY "3 " L.
    MOVE 99 TO L.
    MOVE FUNCTION BYTE-LENGTH(TE(I)) TO L.
    DISPLAY "4 " L.
END PROGRAM PB9853.
