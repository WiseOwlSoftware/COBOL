*>--- conformance-case
*> id: pb8224-reference-modifier-not-closed
*> rules: [1985-SR-IV.4.2.1-4, 2002-SR-8.3.2-4, 2014-SR-8.3.2-4, SR-8.3.5-4]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8224. A reference modifier with no right parenthesis. "Except in pseudo-text, parentheses may appear only in balanced
*> pairs of left and right parentheses" delimiting subscripts, a list of function arguments, a reference modifier, expressions or
*> conditions (§1985:IV.4.2.1 SR4, §2002:8.3.2 SR4, §2014:8.3.2 SR4, §2023:8.3.5 SR4). The control is pb8224_balanced_parentheses.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8224F.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(9) VALUE "12.5".
01 S PIC X(9).
PROCEDURE DIVISION.
MAIN-P.
    MOVE X(1:2 TO S
    STOP RUN.
