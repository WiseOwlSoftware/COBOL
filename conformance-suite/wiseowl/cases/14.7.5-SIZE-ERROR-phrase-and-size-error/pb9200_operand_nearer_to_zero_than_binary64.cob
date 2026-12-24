*>--- conformance-case
*> id: pb9200_operand_nearer_to_zero_than_binary64
*> rules: [GR-14.7.5-5, 2014-GR-14.7.4-6, 2002-GR-14.6.4-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The binary64 intermediate of native arithmetic is WiseOwl COBOL's, and its
*> range is checked (docs/CONFORMANCE.md DOC-A.1-179 (5)). The condition is of
*> "an arithmetic operation on the intermediate data item" that "would cause
*> the new value to be outside of the allowed range" (2023:14.7.5 case 5,
*> 2014:14.7.4 case 6). To bring an operand into binary64 is no operation.
*> R ** N is 0.01 ** 200, the exact value 1.0E-400, nearer to zero than binary64
*> permits. It enters a sum, a difference and a function as zero, so H and the
*> other arguments are the value (lines 1 to 10). A product, a quotient and a
*> power are judged by the operands' own values: zero times 1.0E-400 and zero
*> divided by it are zero, with no zero divisor (11, 12), and an operand
*> outside the range gives a value in it (13 to 16; T ** N is 1.0E+400).
*> Each line is shown twice, without and with the SIZE ERROR phrase: the value
*> is the same and the condition does not exist.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9200B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 H USAGE FLOAT-LONG VALUE 2.
01 ZERO-F USAGE FLOAT-LONG VALUE 0.
01 S USAGE FLOAT-LONG VALUE 1.0E-200.
01 B USAGE FLOAT-LONG VALUE 1.0E+200.
01 R PIC 9V99 VALUE 0.01.
01 T PIC 9(3) VALUE 100.
01 N PIC 9(3) VALUE 200.
01 D PIC 9.
PROCEDURE DIVISION.
MAIN-1.
    COMPUTE D ROUNDED = H + R ** N
    DISPLAY "1 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = H + R ** N
        ON SIZE ERROR DISPLAY "1 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "1 " D
    END-COMPUTE
    COMPUTE D ROUNDED = H - R ** N
    DISPLAY "2 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = H - R ** N
        ON SIZE ERROR DISPLAY "2 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "2 " D
    END-COMPUTE
    COMPUTE D ROUNDED = ZERO-F + R ** N
    DISPLAY "3 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = ZERO-F + R ** N
        ON SIZE ERROR DISPLAY "3 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "3 " D
    END-COMPUTE
    COMPUTE D ROUNDED = FUNCTION SUM (H R ** N)
    DISPLAY "4 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = FUNCTION SUM (H R ** N)
        ON SIZE ERROR DISPLAY "4 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "4 " D
    END-COMPUTE
    COMPUTE D ROUNDED = FUNCTION MEAN (H R ** N)
    DISPLAY "5 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = FUNCTION MEAN (H R ** N)
        ON SIZE ERROR DISPLAY "5 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "5 " D
    END-COMPUTE
    COMPUTE D ROUNDED = FUNCTION RANGE (H R ** N)
    DISPLAY "6 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = FUNCTION RANGE (H R ** N)
        ON SIZE ERROR DISPLAY "6 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "6 " D
    END-COMPUTE
    COMPUTE D ROUNDED = FUNCTION MIDRANGE (H R ** N)
    DISPLAY "7 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = FUNCTION MIDRANGE (H R ** N)
        ON SIZE ERROR DISPLAY "7 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "7 " D
    END-COMPUTE
    COMPUTE D ROUNDED = FUNCTION VARIANCE (H R ** N)
    DISPLAY "8 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = FUNCTION VARIANCE (H R ** N)
        ON SIZE ERROR DISPLAY "8 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "8 " D
    END-COMPUTE
    COMPUTE D ROUNDED = FUNCTION STANDARD-DEVIATION (H R ** N)
    DISPLAY "9 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = FUNCTION STANDARD-DEVIATION (H R ** N)
        ON SIZE ERROR DISPLAY "9 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "9 " D
    END-COMPUTE
    COMPUTE D ROUNDED = FUNCTION PRESENT-VALUE (R ** N H H)
    DISPLAY "10 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = FUNCTION PRESENT-VALUE (R ** N H H)
        ON SIZE ERROR DISPLAY "10 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "10 " D
    END-COMPUTE
    COMPUTE D ROUNDED = ZERO-F * R ** N
    DISPLAY "11 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = ZERO-F * R ** N
        ON SIZE ERROR DISPLAY "11 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "11 " D
    END-COMPUTE
    COMPUTE D ROUNDED = ZERO-F / R ** N
    DISPLAY "12 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = ZERO-F / R ** N
        ON SIZE ERROR DISPLAY "12 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "12 " D
    END-COMPUTE
    COMPUTE D ROUNDED = R ** N * B * B
    DISPLAY "13 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = R ** N * B * B
        ON SIZE ERROR DISPLAY "13 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "13 " D
    END-COMPUTE
    COMPUTE D ROUNDED = (R ** N * B) / S
    DISPLAY "14 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = (R ** N * B) / S
        ON SIZE ERROR DISPLAY "14 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "14 " D
    END-COMPUTE
    COMPUTE D ROUNDED = (R ** N) ** 0.5 * B
    DISPLAY "15 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = (R ** N) ** 0.5 * B
        ON SIZE ERROR DISPLAY "15 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "15 " D
    END-COMPUTE
    COMPUTE D ROUNDED = T ** N * S * S
    DISPLAY "16 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = T ** N * S * S
        ON SIZE ERROR DISPLAY "16 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "16 " D
    END-COMPUTE
    COMPUTE D ROUNDED = H / FUNCTION MAX (H R) + R ** N
    DISPLAY "17 " D
    MOVE 9 TO D
    COMPUTE D ROUNDED = H / FUNCTION MAX (H R) + R ** N
        ON SIZE ERROR DISPLAY "17 SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "17 " D
    END-COMPUTE
    STOP RUN.
