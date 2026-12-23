*>--- conformance-case
*> id: pb8431_sync_group_measured_ahead
*> rules: [GR-13.18.55.4-1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8431 - a group's SYNCHRONIZED clause is each elementary item's own clause, wherever the item's
*> description is asked for.
*>
*> THE RULE. ISO §2023:13.18.55.4 GR1: "When this clause is specified for a group item, it is treated as
*> though it had instead been separately specified for each of the subordinate elementary items for which this
*> clause is permitted." GR2 keeps every other data item out of the bytes of a synchronized item, so a bit item
*> that follows one starts a byte of its own.
*>
*> EXPECTED VALUES, DERIVED. Two bit items of 3 positions are 1 byte side by side and 2 bytes when each is
*> synchronized.
*>   KG, KH: a constant whose value is the BYTE-LENGTH of a group is the length the group has (§2023:13.10.4
*>     GR5), whether the group (KG) or a group above it (KH) writes the clause: 2, as FUNCTION BYTE-LENGTH says.
*>   KU: the same two items with no SYNCHRONIZED clause: 1.
*>   W: §2023:13.18.49.4 GR1 puts the description of A OF G in place of each SAME AS clause, and that
*>     description has the clause: 2. V, over the item of U, has none: 1.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8431M.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KG CONSTANT AS BYTE-LENGTH OF G.
01 KH CONSTANT AS BYTE-LENGTH OF H.
01 KU CONSTANT AS BYTE-LENGTH OF U.
01 G SYNCHRONIZED.
   05 A PIC 1(3) USAGE BIT.
   05 B PIC 1(3) USAGE BIT.
01 T SYNCHRONIZED.
   05 H.
      10 C PIC 1(3) USAGE BIT.
      10 D PIC 1(3) USAGE BIT.
01 U.
   05 E PIC 1(3) USAGE BIT.
   05 F PIC 1(3) USAGE BIT.
01 W.
   05 W1 SAME AS A.
   05 W2 SAME AS A.
01 V.
   05 V1 SAME AS E.
   05 V2 SAME AS E.
01 N PIC 9.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE KG TO N
    DISPLAY "KG " N
    MOVE FUNCTION BYTE-LENGTH (G) TO N
    DISPLAY "G  " N
    MOVE KH TO N
    DISPLAY "KH " N
    MOVE FUNCTION BYTE-LENGTH (H) TO N
    DISPLAY "H  " N
    MOVE KU TO N
    DISPLAY "KU " N
    MOVE FUNCTION BYTE-LENGTH (U) TO N
    DISPLAY "U  " N
    MOVE FUNCTION BYTE-LENGTH (W) TO N
    DISPLAY "W  " N
    MOVE FUNCTION BYTE-LENGTH (V) TO N
    DISPLAY "V  " N
    STOP RUN.
END PROGRAM PB8431M.
