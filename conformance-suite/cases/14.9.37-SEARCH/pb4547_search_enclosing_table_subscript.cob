*>--- conformance-case
*> id: pb4547_search_enclosing_table_subscript
*> rules: [SR-14.9.37.3-2, SR-14.9.37.3-3]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4547, PB4613. Fails on the fault that record is of: SEARCH of a nested table does not accept the enclosing
*> table's subscript (SEARCH H (GI): "unexpected (, expecting WHEN").
*> Under ISO/IEC 1989:2023 the program is legal and prints `FOUND 8` (G (2) holds 7, 8, 9; the first element greater than 7
*> is the second).
*> §2023:14.9.37.3 2): "The data description of identifier-1 shall contain an OCCURS clause with an INDEXED phrase and
*> identifier-1 shall not be subscripted at the level for which the SEARCH is applicable." The subscript GI is at the level
*> of G, not at the searched level of H.
*> §2023:14.9.37.3 3): "Identifier-1 may be contained within one or more other tables, for which the subscripting is still
*> required." H is contained in G, so the subscript for G is the one the rule speaks of.
*> §2023:14.9.37.3 1) forbids only reference modification: "Identifier-1 shall not be reference-modified."
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4547FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T-VALS PIC X(6) VALUE "123789".
01 T REDEFINES T-VALS.
   05 G OCCURS 2 TIMES INDEXED BY GI.
      10 H PIC 9 OCCURS 3 TIMES INDEXED BY HI.
PROCEDURE DIVISION.
    SET GI TO 2
    SET HI TO 1
    SEARCH H (GI)
        AT END DISPLAY "NOT FOUND"
        WHEN H (GI, HI) > 7
            DISPLAY "FOUND " H (GI, HI)
    END-SEARCH
    STOP RUN.
