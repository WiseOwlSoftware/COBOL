*>--- conformance-case
*> id: boolean-operand-alphanumeric-literal
*> rules: [SR-8.8.2-p1, 2014-SR-8.8.2-p1, 2002-SR-8.8.2-p1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: boolean_operands_of_three_kinds
*> source-format: free
*>---
*> §2023:8.8.2: the literal that a boolean expression may be is "a boolean literal". The literal of the marked line is
*> alphanumeric, though its characters are 1 and 0.
*> Fails if such a literal is converted.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12BO3.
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
    COMPUTE R = P B-OR "1010" *> <<
    MOVE R TO X
    DISPLAY X
    STOP RUN.
