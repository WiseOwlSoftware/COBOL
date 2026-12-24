*>--- conformance-case
*> id: pb70-refmod-binary-item
*> rules: [SR-8.4.3.3.3-1, 2014-SR-8.4.2.3.2-1, 2002-SR-8.4.2.3.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: reference-modification-of-listed-items
*> requires: [A.3-15]
*> source-format: free
*>---
*> §2023:8.4.3.3.3 SR1, §2014:8.4.2.3.2 SR1 and §2002:8.4.2.3.2 SR1 list the items that identifier-1 of a reference
*> modification may reference, and of the numeric ones only "a numeric data item of usage display or national".
*> The marked statement moves to positions of BN, a numeric item of usage binary.
*> Fails if a compiler accepts it, be it that it changes bytes of the binary value or none.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB70NBINARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 DN PIC 9(4) USAGE DISPLAY VALUE 9934.
01 BN PIC 9(4) USAGE BINARY VALUE 9934.
01 IX USAGE INDEX.
01 WG.
   05 W1 PIC X(2) VALUE "AB".
   05 W2 PIC 9(3) VALUE 345.
01 ST-T TYPEDEF STRONG.
   05 SA PIC X(2).
   05 SB PIC 9(3).
01 ST TYPE ST-T.
01 R PIC X(2) VALUE "12".
01 R2 PIC X(2).
01 R3 PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "PQ" TO SA OF ST.
    MOVE 678 TO SB OF ST.
    MOVE R TO BN(1:2). *> <<
    MOVE R TO DN(4:1).
    MOVE WG(2:2) TO R2.
    MOVE SA OF ST (2:1) TO R3.
    DISPLAY DN(1:4) " " R2 " " R3.
    STOP RUN.
