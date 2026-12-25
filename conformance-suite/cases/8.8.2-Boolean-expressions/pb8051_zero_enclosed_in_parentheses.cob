*>--- conformance-case
*> id: pb8051_zero_enclosed_in_parentheses
*> rules: [SR-8.8.2-p1, FMT-8.8.4.2.2, GR-8.3.3.6.4-4, 2002-SR-8.8.2-p1, 2002-FMT-8.8.4.1.1.1,
*>    2014-FMT-8.8.4.1.1.1, 2002-SR-8.8.2-5, 2014-SR-8.8.2-5,
*>    SR-8.8.2-6, 2002-GR-8.3.1.2.5.3-3, 2014-GR-8.3.1.2.5.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> kb/Work PB8051. A boolean expression may be "the figurative constant ZERO (ZEROS, ZEROES)" and "a boolean
*> expression enclosed in parentheses" (§2023:8.8.2; §2014:8.8.2; §2002:8.8.2), so (ZERO) is one where a boolean
*> expression stands: beside a boolean operand of a relation (§2023:8.8.4.2.2; §2014:8.8.4.1.1.1; §2002:8.8.4.1.1.1, Format 2),
*> in COMPUTE Format 2, as an operand of a boolean operator, and as a selection object or subject. It is an arithmetic
*> expression where one stands (§2023:8.8.1.1; §2014:8.8.1; §2002:8.8.1). (ALL B"1") is an ALL literal in parentheses.
*> M is B"0" and L is B"1".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8051PA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L PIC 1 VALUE B"1".
01 M PIC 1 VALUE B"0".
01 B PIC 1(3) VALUE B"111".
01 N PIC 9 VALUE 0.
PROCEDURE DIVISION.
    IF (ZERO) = M DISPLAY "LEFT TRUE" ELSE DISPLAY "LEFT FALSE" END-IF
    IF L = ((ZEROS)) DISPLAY "RIGHT TRUE" ELSE DISPLAY "RIGHT FALSE" END-IF
    IF (ALL B"1") = B DISPLAY "ALL TRUE" ELSE DISPLAY "ALL FALSE" END-IF
    IF (ZERO) B-OR L DISPLAY "OPERAND TRUE" ELSE DISPLAY "OPERAND FALSE" END-IF
    IF (ZERO) = N DISPLAY "NUMERIC TRUE" ELSE DISPLAY "NUMERIC FALSE" END-IF
    COMPUTE B = (ZERO)
    IF B = B"000" DISPLAY "STORED TRUE" ELSE DISPLAY "STORED FALSE" END-IF
    COMPUTE N = (ZERO) + 1
    IF N = 1 DISPLAY "SUM TRUE" ELSE DISPLAY "SUM FALSE" END-IF
    EVALUATE M WHEN (ZERO) DISPLAY "OBJECT TRUE" WHEN OTHER DISPLAY "OBJECT FALSE" END-EVALUATE
    EVALUATE (ZERO) WHEN L DISPLAY "SUBJECT L" WHEN M DISPLAY "SUBJECT M" END-EVALUATE
    STOP RUN.
END PROGRAM PB8051PA.
