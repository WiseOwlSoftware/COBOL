*>--- conformance-case
*> id: boolean-operand-space
*> rules: [SR-8.8.2-p1, 2014-SR-8.8.2-p1, 2002-SR-8.8.2-p1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: boolean_operands_of_three_kinds
*> source-format: free
*>---
*> §2023:8.8.2: of the figurative constants a boolean expression may be "the figurative constant ZERO (ZEROS, ZEROES)" and
*> ALL literal. The marked line has SPACE.
*> Fails if every figurative constant is taken as an operand.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12BO2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P PIC 1(4) USAGE DISPLAY VALUE B"1100".
01 R PIC 1(4) USAGE DISPLAY.
01 X PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R = P B-XOR ALL B"1"
    MOVE R TO X
    DISPLAY X
    COMPUTE R = P B-OR SPACE *> <<
    MOVE R TO X
    DISPLAY X
    COMPUTE R = P B-OR B"1010"
    MOVE R TO X
    DISPLAY X
    STOP RUN.
