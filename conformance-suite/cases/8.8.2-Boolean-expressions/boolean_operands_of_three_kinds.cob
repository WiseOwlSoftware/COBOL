*>--- conformance-case
*> id: boolean_operands_of_three_kinds
*> rules: [SR-8.8.2-p1, 2014-SR-8.8.2-p1, 2002-SR-8.8.2-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of boolean-operand-all-alphanumeric-literal, boolean-operand-space and boolean-operand-alphanumeric-literal.
*> §2023:8.8.2: the operands are ALL of a boolean literal (1100 B-XOR 1111), ZERO (1100 B-OR 0000) and a boolean literal
*> (1100 B-OR 1010).
IDENTIFICATION DIVISION.
PROGRAM-ID. M12BOK.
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
    COMPUTE R = P B-OR ZERO
    MOVE R TO X
    DISPLAY X
    COMPUTE R = P B-OR B"1010"
    MOVE R TO X
    DISPLAY X
    STOP RUN.
