*>--- conformance-case
*> id: initialize_index_item_and_redefining_item
*> rules: [2014-GR-14.9.19.3-5, 2002-GR-14.8.19.3-5, GR-14.9.20.4-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2014:14.9.19.3 GR5 a) (§2023:14.9.20.4 GR5 a), §2002:14.8.19.3 GR5 a)): excluded as receiving operands are
*> "1. Any identifiers that are not valid receiving operands of a MOVE statement", and 3. an item subordinate to
*> identifier-1 with a REDEFINES clause. "However, identifier-1 may itself have a REDEFINES clause".
*> An index data item is no receiving operand of a MOVE statement: INITIALIZE of its group sets the item beside
*> it to spaces and leaves the index data item, which is copied back to an index and compared with 5. INITIALIZE
*> of R1, which redefines B1, sets RN to zeros and RX to spaces, and B1 shows it.
*> Excluded too are an item with a RENAMES clause and one subordinate to an item with a REDEFINES clause, while
*> identifier-1 may "be subordinate to a data item with a REDEFINES clause". INITIALIZE of G2 sets A2 to spaces: BN,
*> below a redefinition of it, and R2, which renames BN, give it no zeros. INITIALIZE of DN, below a redefinition of
*> C2, sets the first two characters of C2 to zeros.
*> A compiler that clears the whole storage of the group displays CHANGED; one that takes no item with a
*> REDEFINES clause leaves ABCD in B1; one that takes BN or R2 shows zeros in A2.
IDENTIFICATION DIVISION.
PROGRAM-ID. INIIXRED.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC X OCCURS 9 INDEXED BY I.
01 G.
   05 IXD USAGE INDEX.
   05 A PIC X(2).
01 B1 PIC X(4).
01 R1 REDEFINES B1.
   05 RN PIC 9(2).
   05 RX PIC X(2).
01 G2.
   05 A2 PIC X(4).
   05 B2 REDEFINES A2.
      10 BN PIC 9(4).
   66 R2 RENAMES BN.
01 H.
   05 C2 PIC X(4).
   05 D2 REDEFINES C2.
      10 DN PIC 9(2).
      10 DX PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    SET I TO 5
    SET IXD TO I
    MOVE "QQ" TO A
    INITIALIZE G
    SET I TO 1
    SET I TO IXD
    IF I = 5
        DISPLAY "INDEX DATA ITEM KEPT"
    ELSE
        DISPLAY "INDEX DATA ITEM CHANGED"
    END-IF
    DISPLAY "A  [" A "]"
    MOVE "ABCD" TO B1
    INITIALIZE R1
    DISPLAY "B1 [" B1 "]"
    MOVE "ABCD" TO A2
    INITIALIZE G2
    DISPLAY "A2 [" A2 "]"
    MOVE "EFGH" TO C2
    INITIALIZE DN
    DISPLAY "C2 [" C2 "]"
    STOP RUN.
