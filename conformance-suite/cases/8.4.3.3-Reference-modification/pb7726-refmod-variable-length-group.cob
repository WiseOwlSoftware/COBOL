*>--- conformance-case
*> id: pb7726-refmod-variable-length-group
*> rules: [SR-8.4.3.3.3-1, 2014-SR-8.4.2.3.2-1]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: reference-modification-of-a-fixed-length-group
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:8.4.3.3.3 SR1, §2014:8.4.2.3.2 SR1: a reference modification may be of "a group item that is neither a
*> strongly-typed group nor a variable-length group".
*> The marked statement moves positions of G, which holds a dynamic-length elementary item and so is a variable-length group
*> (§2023:8.5.1.12, §2014:8.5.1.9).
*> Fails if a compiler takes G as any other group.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7726CF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F.
   05 A PIC X(4) VALUE "ABCD".
01 G.
   05 V PIC X DYNAMIC LENGTH LIMIT IS 4.
01 T PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "WXYZ" TO V.
    MOVE G(1:2) TO T. *> <<
    DISPLAY T.
    STOP RUN.
