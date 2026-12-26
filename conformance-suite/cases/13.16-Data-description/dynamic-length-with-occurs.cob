*>--- conformance-case
*> id: dynamic-length-with-occurs
*> rules: [SR-13.16.3-18, 2014-SR-13.16.2-18]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: dynamic-length-with-occurs-control
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:13.16.3 SR18 (§2014:13.16.2 SR18): "If a DYNAMIC LENGTH clause is
*> specified, the only other clauses permitted are level-number, entry-name,
*> PICTURE, USAGE, and VALUE." The marked entry has the OCCURS clause too.
*> Accepted by a compiler that refuses GLOBAL there and no other clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BDLO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L PIC Z9.
01 G.
    05 T PIC X DYNAMIC LENGTH OCCURS 2. *> <<
PROCEDURE DIVISION.
MAIN-P.
    MOVE "AB" TO T(1)
    MOVE "C" TO T(2)
    COMPUTE L = FUNCTION LENGTH(T(1))
    DISPLAY L
    COMPUTE L = FUNCTION LENGTH(T(2))
    DISPLAY L
    STOP RUN.
