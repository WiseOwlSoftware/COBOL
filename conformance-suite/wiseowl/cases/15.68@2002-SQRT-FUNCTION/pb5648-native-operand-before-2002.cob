*>--- conformance-case
*> id: pb5648-native-operand-before-2002
*> rules: [2002-RV-15.68.3-3]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB5648. Native arithmetic stays in force under ARITHMETIC IS STANDARD for an operation with a BINARY-LONG or
*> FLOAT-LONG operand (§2002:8.8.1.3); the OPTIONS paragraph, its ARITHMETIC clause and those usages are COBOL-2002
*> introductions, so a COBOL-85 program that writes them is refused: the program of the 2002 test
*> pb5648-native-operand-under-standard in miniature.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5648B.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BL USAGE BINARY-LONG VALUE 20.
01 R PIC 9V9(30).
PROCEDURE DIVISION.
MAIN-PARA.
    COMPUTE R = BL / 3
    DISPLAY R
    STOP RUN.
