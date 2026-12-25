*>--- conformance-case
*> id: pb8224-argument-list-not-closed
*> rules: [2002-SR-8.3.2-4, 2014-SR-8.3.2-4, SR-8.3.5-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb8224-argument-list-not-closed-control
*> source-format: free
*>---
*> kb/Work PB8224. The argument list of FUNCTION REVERSE has no right
*> parenthesis. "Except in pseudo-text, parentheses may appear only in
*> balanced pairs of left and right parentheses" delimiting subscripts, a
*> list of function arguments, a reference modifier, expressions or
*> conditions (§2002:8.3.2 SR4, §2014:8.3.2 SR4, §2023:8.3.5 SR4).
*> Fails if the reader of the list ends it at the word TO.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8224A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4) VALUE "12.5".
01 S PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION REVERSE(X TO S. *> <<
    DISPLAY S.
    STOP RUN.
