*>--- conformance-case
*> id: pb4558_typed_table_condition_name
*> rules: [GR-13.18.57.4-1, GR-13.18.57.4-2, SR-8.4.2.3.3-2, GR-13.18.58.4-1, 2014-GR-13.18.57.3-1, 2014-GR-13.18.57.3-2,
*>    2014-SR-8.4.1.2.2-2, 2014-GR-13.18.58.3-1]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4558, PB4613. Fails on the fault that record is of: a condition-name inherited through a TYPE clause inside a
*> TYPEDEF, under an OCCURS, cannot be subscripted ('T-ON' cannot be subscripted).
*> The program is legal and prints `A NY`.
*> §2023:13.18.57.4: "as though the data description identified by type-name-1 had been coded in place of the TYPE clause".
*> General rule 1: A, and each O-LINE in it, is described as though T-ITEM's entries, its level 88 entry included, were
*> written there.
*> §2023:13.18.57.4: "the subject of the entry is a group whose subordinate elements have the same names, descriptions, and
*> hierarchy as the subordinate elements of type-name-1". General rule 2 a).
*> §2023:8.4.2.3.3: "the conditional variable associated with qualified-condition-name-1 shall contain an OCCURS clause or
*> shall be subordinate to a data description entry that contains an OCCURS clause". Syntax rule 2: T-FLAG of O-LINE of A is
*> subordinate to O-LINE, which has the OCCURS clause, so T-ON takes one subscript.
*> §2023:13.18.58.4: "Subordinate data description entries, condition-name entries, and RENAMES clauses are part of the type
*> declaration of that type." General rule 1: the level 88 T-ON belongs to T-ITEM and is assumed, with T-FLAG, wherever
*> T-ITEM is used, including inside the type declaration T-ORDER.
*> The TYPEDEF and TYPE clauses arrived with ISO/IEC 1989:2002, and the 2014 text carries the same general rules.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4558FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T-ITEM IS TYPEDEF.
   05 T-FLAG PIC X.
      88 T-ON VALUE "Y".
01 T-ORDER IS TYPEDEF.
   05 O-LINE TYPE T-ITEM OCCURS 2 TIMES.
01 A TYPE T-ORDER.
PROCEDURE DIVISION.
    MOVE "NN" TO A
    SET T-ON OF O-LINE OF A (2) TO TRUE
    DISPLAY "A " A
    STOP RUN.
