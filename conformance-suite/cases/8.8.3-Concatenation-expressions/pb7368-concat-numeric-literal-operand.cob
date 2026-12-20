*>--- conformance-case
*> id: pb7368-concat-numeric-literal-operand
*> rules: [SR-8.8.3.2-1]
*> source-format: free
*> portable: unverified
*>---
*> ISO 8.8.3.2 SR1: "Both operands shall be of the same class, either alphanumeric, boolean,
*> or national". 12 is a numeric literal (8.3.3.3), so "ITEM " & 12
*> breaks SR1, and the refusal is that rule's (COBOL1540), not a stray-token parse error.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7368C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 LABEL-TEXT PIC X(8) VALUE "ITEM " & 12.
PROCEDURE DIVISION.
MAIN.
    DISPLAY LABEL-TEXT.
    STOP RUN.
