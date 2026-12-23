*>--- conformance-case
*> id: pb7930_selection_of_a_wide_list
*> rules: [RV-15.59.4-1, RV-15.63.4-1, 2002-RV-15.47.3-1,
*>    2002-RV-15.51.3-1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7930 - MAX and MIN over a 31-digit integer beside a fraction.
*> 15.59.4 RV1: "The returned value is the content of the argument-1 having
*> the greatest value"; 15.63.4 RV1 says the same of the least. The
*> comparisons are those of simple conditions, which compare any two
*> numeric operands. (2002: 15.47.3 RV1, 15.51.3 RV1; 2014: 15.55.3,
*> 15.59.3, the same words.)
*>
*> A holds 31 digits and B 8 fraction digits: written at one scale A needs
*> 39 digits. No step of the rule asks for that common scale, so each leg
*> selects A, or N of A's magnitude below zero. A processor that aligns the
*> list ends the run or raises a size error for a value its receiver holds.
*>   MAX, MIN    MOVE of the selected content to an item of its size.
*>   TWO         one MOVE to two receivers.
*>   REL, CASE   the value in a relation and as an EVALUATE subject.
*>   ALL         the list is a table, E (2) = A among sevens, and B.
*>   NEST        MAX of B and MAX (A B).
*>   SUB         the value as an operand of an expression.
*>   SIZE        A does not fit 9(5): the size error condition exists and SM
*>               is unchanged; without the phrase a MOVE keeps the low-order
*>               digits of A, 78907.
*>   SMALL       the same lists where B is the greatest and the least.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7930.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(31) VALUE 9234567890123456789012345678907.
01 N PIC S9(31) VALUE -9234567890123456789012345678907.
01 B PIC 9V9(8) VALUE 0.5.
01 Z PIC 9(31) VALUE 0.
01 M PIC 9(31).
01 K PIC S9(31).
01 K2 PIC S9(31).
01 SM PIC 9(5) VALUE 12345.
01 X PIC 9.9(8).
01 T.
   05 E PIC 9(31) OCCURS 3 TIMES.
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION MAX(A B) TO M
    IF M = A DISPLAY "MAX OK" ELSE DISPLAY "MAX BAD" END-IF
    MOVE FUNCTION MIN(B N) TO K
    IF K = N DISPLAY "MIN OK" ELSE DISPLAY "MIN BAD" END-IF
    MOVE 0 TO K
    MOVE FUNCTION MIN(N B) TO K K2
    IF K = N AND K2 = N DISPLAY "TWO OK" ELSE DISPLAY "TWO BAD" END-IF
    IF FUNCTION MAX(A B) = A
        DISPLAY "REL OK"
    ELSE
        DISPLAY "REL BAD"
    END-IF
    EVALUATE FUNCTION MAX(B A)
        WHEN A DISPLAY "CASE OK"
        WHEN OTHER DISPLAY "CASE BAD"
    END-EVALUATE
    MOVE 7 TO E(1) E(3)
    MOVE A TO E(2)
    IF FUNCTION MAX(E(ALL) B) = A
        DISPLAY "ALL OK"
    ELSE
        DISPLAY "ALL BAD"
    END-IF
    IF FUNCTION MAX(B FUNCTION MAX(A B)) = A
        DISPLAY "NEST OK"
    ELSE
        DISPLAY "NEST BAD"
    END-IF
    IF FUNCTION MAX(A B) - 1 = A - 1
        DISPLAY "SUB OK"
    ELSE
        DISPLAY "SUB BAD"
    END-IF
    COMPUTE SM = FUNCTION MAX(A B)
        ON SIZE ERROR DISPLAY "SIZE " SM
        NOT ON SIZE ERROR DISPLAY "NO SIZE " SM
    END-COMPUTE
    MOVE FUNCTION MAX(A B) TO SM
    DISPLAY "LOW " SM
    MOVE FUNCTION MAX(Z B) TO X
    DISPLAY "SMALL " X
    MOVE FUNCTION MIN(A B) TO X
    DISPLAY "SMALL " X
    STOP RUN.
