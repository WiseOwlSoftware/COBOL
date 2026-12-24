*>--- conformance-case
*> id: pb70-refmod-leaf-under-strong-group
*> rules: [SR-8.4.3.3.3-1, 2014-SR-8.4.2.3.2-1, 2002-SR-8.4.2.3.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: reference-modification-of-listed-items
*> requires: [A.3-15]
*> source-format: free
*>---
*> §2023:8.4.3.3.3 SR1, §2014:8.4.2.3.2 SR1 and §2002:8.4.2.3.2 SR1 list the items that identifier-1 of a reference
*> modification may reference, and of the numeric ones only one "that is not subordinate to a strongly-typed group item".
*> The marked statement moves a position of SB, a numeric item of the strongly-typed group ST. (The alphanumeric item SA of
*> the same group is a listed item, and the control modifies it.)
*> Fails if a compiler takes SB as any other numeric item of usage display.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB70NSTRONGLEAF.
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
    MOVE R TO DN(1:2).
    MOVE R TO DN(4:1).
    MOVE WG(2:2) TO R2.
    MOVE SB OF ST (2:1) TO R3. *> <<
    DISPLAY DN(1:4) " " R2 " " R3.
    STOP RUN.
