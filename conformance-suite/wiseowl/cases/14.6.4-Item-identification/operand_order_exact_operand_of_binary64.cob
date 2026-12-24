*>--- conformance-case
*> id: operand_order_exact_operand_of_binary64
*> rules: [GR-14.6.4-p2, 2014-GR-14.6.4-p2, 2002-GR-14.5.4-p2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> ISO 14.6.4: "the identifiers within a statement are evaluated in left
*> to right order as the first operation of the execution of that
*> statement" (docs/conformance D-OPERAND-ORDER), so the subscript out of
*> range is the condition that exists, whatever an operator written before
*> it would set. The operators here have an exact operand that WiseOwl
*> COBOL's binary64 intermediate does not hold (DOC-A.1-179 (5)): R ** N is
*> 1.0E-400 and T ** N is 1.0E+400.
*> 1 to 6: E (I) is out of range and is written after the operation.
*> 7 to 12: the same operations with E (1), whose own condition exists.
*> D keeps its content throughout.
>>TURN EC-BOUND EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. OPORDX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TB.
   05 E PIC 9 OCCURS 3 VALUE 2.
01 I PIC 99 VALUE 4.
01 H USAGE FLOAT-LONG VALUE 2.
01 R PIC 9V99 VALUE 0.01.
01 T PIC 9(3) VALUE 100.
01 N PIC 9(3) VALUE 200.
01 D PIC 9 VALUE 7.
01 EN PIC X(20).
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
D1P.
    DISPLAY "  SUBSCRIPT"
    RESUME AT NEXT STATEMENT.
D2 SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE.
D2P.
    MOVE FUNCTION EXCEPTION-STATUS TO EN
    DISPLAY "  " EN "|"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
M1.
    DISPLAY "01"
    COMPUTE D = H * R ** N + E(I)
    DISPLAY "02"
    COMPUTE D = H / R ** N + E(I)
    DISPLAY "03"
    COMPUTE D = R ** N / H + E(I)
    DISPLAY "04"
    COMPUTE D = H * T ** N * E(I)
    DISPLAY "05"
    COMPUTE D = (T ** N) ** H + E(I)
    DISPLAY "06"
    IF H * T ** N > E(I) DISPLAY "  TRUE" ELSE DISPLAY "  FALSE" END-IF
    DISPLAY "07"
    COMPUTE D = H * R ** N + E(1)
    DISPLAY "08"
    COMPUTE D = H / R ** N + E(1)
    DISPLAY "09"
    COMPUTE D = R ** N / H + E(1)
    DISPLAY "10"
    COMPUTE D = H * T ** N * E(1)
    DISPLAY "11"
    COMPUTE D = (T ** N) ** H + E(1)
    DISPLAY "12"
    IF H * T ** N > E(1) DISPLAY "  TRUE" ELSE DISPLAY "  FALSE" END-IF
    DISPLAY "D " D
    STOP RUN.
