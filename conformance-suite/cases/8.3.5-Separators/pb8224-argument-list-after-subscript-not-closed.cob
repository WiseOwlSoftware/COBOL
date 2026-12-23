*>--- conformance-case
*> id: pb8224-argument-list-after-subscript-not-closed
*> rules: [2002-SR-8.3.2-4, 2014-SR-8.3.2-4, SR-8.3.5-4]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8224. The right parentheses close the subscripts of the arguments, and none closes the argument list. "Except in
*> pseudo-text, parentheses may appear only in balanced pairs of left and right parentheses" delimiting subscripts, a list of
*> function arguments, a reference modifier, expressions or conditions (§1985:IV.4.2.1 SR4, §2002:8.3.2 SR4, §2014:8.3.2 SR4,
*> §2023:8.3.5 SR4). The control is pb8224_balanced_parentheses.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8224C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(9) VALUE "12.5".
01 S PIC X(9).
01 T.
   02 E PIC 9 OCCURS 3 TIMES.
01 N PIC 9(4)V99.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE N = FUNCTION MAX(E(1) E(2)
    STOP RUN.
