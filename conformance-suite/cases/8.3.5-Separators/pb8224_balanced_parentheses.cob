*>--- conformance-case
*> id: pb8224_balanced_parentheses
*> rules: [2002-SR-8.3.2-4, 2014-SR-8.3.2-4, SR-8.3.5-4]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8224. The control of the refusals beside it: the same lists and modifiers with their right parentheses. "Except in
*> pseudo-text, parentheses may appear only in balanced pairs of left and right parentheses" delimiting subscripts, a list of
*> function arguments, a reference modifier, expressions or conditions (§1985:IV.4.2.1 SR4, §2002:8.3.2 SR4, §2014:8.3.2 SR4,
*> §2023:8.3.5 SR4). X is 12.5 and five spaces: its reverse is five spaces and 5.21, reversed again it is X; the greater of the
*> elements 7 and 4 is 7; X has 9 characters; the first element is 7; the first two characters are 12.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8224J.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(9) VALUE "12.5".
01 S PIC X(9).
01 N PIC 9.
01 T.
   02 E PIC 9 OCCURS 3 TIMES.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 742 TO T
    MOVE FUNCTION REVERSE(X) TO S
    DISPLAY "[" S "]"
    DISPLAY "[" FUNCTION REVERSE(FUNCTION REVERSE(X)) "]"
    COMPUTE N = FUNCTION MAX(E(1) E(2))
    DISPLAY N
    IF FUNCTION LENGTH(X) > 3 DISPLAY "LONG" END-IF
    MOVE E(1) TO S
    DISPLAY "[" S "]"
    MOVE X(1:2) TO S
    DISPLAY "[" S "]"
    STOP RUN.
