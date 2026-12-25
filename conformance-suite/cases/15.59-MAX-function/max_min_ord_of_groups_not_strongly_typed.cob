*>--- conformance-case
*> id: max_min_ord_of_groups_not_strongly_typed
*> rules: [AR-15.59.3-1, AR-15.63.3-1, AR-15.71.3-1, AR-15.72.3-1,
*>    2014-AR-15.55.2-1, 2014-AR-15.59.2-1, 2014-AR-15.66.2-1,
*>    2014-AR-15.67.2-1, 2002-AR-15.47.2-1, 2002-AR-15.51.2-1,
*>    2002-AR-15.58.2-1, 2002-AR-15.59.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:15.47.2 AR1, §2014:15.55.2 AR1 and §2023:15.59.3 AR1 (and the same
*> rule of MIN, ORD-MAX and ORD-MIN): argument-1 shall not be "a
*> strongly-typed group item". Three arguments that are none are taken: PG,
*> a group without a type; WG, a group of a type declared without STRONG; and
*> TF, an elementary item of a strongly-typed group.
*> The arguments of each function are one item, written twice for the groups
*> and once for TF, so the value is its content, and the first is the
*> position of ORD-MAX and ORD-MIN.
*> Fails if every group item is refused, every item described with TYPE, or
*> every item that belongs to a strongly-typed group.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRPARGS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PG.
   05 PIC X(2) VALUE "CD".
   05 PIC X(2) VALUE "GH".
01 WDEF TYPEDEF.
   05 WF PIC X(2).
01 WG TYPE WDEF.
01 TDEF TYPEDEF STRONG.
   05 TF PIC X(2).
01 SG TYPE TDEF.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "EF" TO WF OF WG
    MOVE "AB" TO TF OF SG
    DISPLAY "GROUP"
    DISPLAY FUNCTION MAX(PG PG)
    DISPLAY FUNCTION MIN(PG PG)
    MOVE FUNCTION ORD-MAX(PG PG) TO E
    DISPLAY E
    MOVE FUNCTION ORD-MIN(PG PG) TO E
    DISPLAY E
    DISPLAY "GROUP OF A WEAK TYPE"
    DISPLAY FUNCTION MAX(WG WG)
    DISPLAY FUNCTION MIN(WG WG)
    MOVE FUNCTION ORD-MAX(WG WG) TO E
    DISPLAY E
    MOVE FUNCTION ORD-MIN(WG WG) TO E
    DISPLAY E
    DISPLAY "ITEM OF A STRONG TYPE"
    DISPLAY FUNCTION MAX(TF OF SG)
    DISPLAY FUNCTION MIN(TF OF SG)
    MOVE FUNCTION ORD-MAX(TF OF SG) TO E
    DISPLAY E
    MOVE FUNCTION ORD-MIN(TF OF SG) TO E
    DISPLAY E
    STOP RUN.
