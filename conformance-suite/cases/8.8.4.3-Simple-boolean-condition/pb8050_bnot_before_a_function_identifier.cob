*>--- conformance-case
*> id: pb8050_bnot_before_a_function_identifier
*> rules: [FMT-8.8.4.3.2, FMT-8.8.4.2.2, GR-8.8.4.3.4-2, 2002-FMT-8.8.4.1.2.1, 2002-GR-8.8.4.1.2.3-2,
*>    2014-GR-8.8.4.1.2.3-1, 2014-GR-8.8.4.1.2.3-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> kb/Work PB8050. A boolean expression may be "an identifier referencing a boolean data item" and "a boolean
*> expression preceded by a unary boolean operator" (§2023:8.8.2; §2014:8.8.2; §2002:8.8.2). A function-identifier is
*> an identifier (§2023:8.4.3.1.2; §2014:8.4.2.1.1; §2002:8.4.2.1.1), so B-NOT FUNCTION ... is boolean-expression-1 of a boolean
*> condition (§2023:8.8.4.3.2; §2014:8.8.4.1.2.1; §2002:8.8.4.1.2.1) and an operand of a boolean relation.
*> BOOLEAN-OF-INTEGER(0 1) is B"0"; B-NOT makes it B"1". ALL B"0" is an ALL literal, B"1" after B-NOT.
*> The last two lines: NOT boolean-expression-1 "evaluates to the reverse truth-value of boolean-expression-1"
*> (§2023:8.8.4.3.4 GR2; §2014:8.8.4.1.2.3 GR2; §2002:8.8.4.1.2.3 GR2), of the whole expression: Z B-OR L is 1, so NOT is
*> false, and L B-AND Z is 0, so NOT is true. NOT bound to the first operand gives the opposite of both.
*> Each leg fails when B-NOT is taken for a user-defined word before an operand that no data-name begins.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8050PB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L PIC 1 VALUE B"1".
01 Z PIC 1 VALUE B"0".
01 N PIC 9.
PROCEDURE DIVISION.
    IF B-NOT FUNCTION BOOLEAN-OF-INTEGER(0 1)
        DISPLAY "CONDITION TRUE" ELSE DISPLAY "CONDITION FALSE" END-IF
    IF B-NOT FUNCTION BOOLEAN-OF-INTEGER(0 1) = L
        DISPLAY "RELATION TRUE" ELSE DISPLAY "RELATION FALSE" END-IF
    IF L = B-NOT FUNCTION BOOLEAN-OF-INTEGER(0 1)
        DISPLAY "RIGHT TRUE" ELSE DISPLAY "RIGHT FALSE" END-IF
    IF NOT B-NOT FUNCTION BOOLEAN-OF-INTEGER(0 1)
        DISPLAY "NEGATED TRUE" ELSE DISPLAY "NEGATED FALSE" END-IF
    IF B-NOT ALL B"0" = L
        DISPLAY "ALL TRUE" ELSE DISPLAY "ALL FALSE" END-IF
    EVALUATE TRUE
        WHEN B-NOT FUNCTION BOOLEAN-OF-INTEGER(0 1) DISPLAY "WHEN TRUE"
        WHEN OTHER DISPLAY "WHEN FALSE"
    END-EVALUATE
    EVALUATE B-NOT FUNCTION BOOLEAN-OF-INTEGER(0 1)
        WHEN B-NOT FUNCTION BOOLEAN-OF-INTEGER(1 1) DISPLAY "SUBJECT FALSE"
        WHEN NOT B-NOT L DISPLAY "SUBJECT TRUE"
    END-EVALUATE
    PERFORM UNTIL B-NOT FUNCTION BOOLEAN-OF-INTEGER(0 1)
        DISPLAY "LOOPED" STOP RUN
    END-PERFORM
    COMPUTE N = FUNCTION INTEGER-OF-BOOLEAN(
        B-NOT FUNCTION BOOLEAN-OF-INTEGER(0 1))
    IF N = 1 DISPLAY "ARGUMENT TRUE" ELSE DISPLAY "ARGUMENT FALSE" END-IF
    IF NOT Z B-OR L DISPLAY "WHOLE OR TRUE" ELSE DISPLAY "WHOLE OR FALSE" END-IF
    IF NOT L B-AND Z DISPLAY "WHOLE AND TRUE" ELSE DISPLAY "WHOLE AND FALSE" END-IF
    STOP RUN.
END PROGRAM PB8050PB.
