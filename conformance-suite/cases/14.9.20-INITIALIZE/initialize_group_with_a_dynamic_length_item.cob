*>--- conformance-case
*> id: initialize_group_with_a_dynamic_length_item
*> rules: [GR-14.9.20.4-7]
*> accept: {from: 2023}
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:14.9.20.4 GR7: "When a dynamic-length elementary item is initialized, its length is set to zero." D is
*> initialized as an item of the group G, not by its own name. Its length is 5 before the statement and 0 after it.
*> F, the item of fixed length in the group, takes the figurative constant SPACES (GR6 c).
*> Fails if the spaces of the group go to D and its length stays 5, or becomes 1.
IDENTIFICATION DIVISION.
PROGRAM-ID. INITGDYN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 F PIC X(2).
   05 D PIC X DYNAMIC LENGTH.
01 LEN PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "AB" TO F
    MOVE "HELLO" TO D
    MOVE FUNCTION LENGTH (D) TO LEN
    DISPLAY "BEFORE [" F "] [" D "] " LEN
    INITIALIZE G
    MOVE FUNCTION LENGTH (D) TO LEN
    DISPLAY "AFTER [" F "] [" D "] " LEN
    STOP RUN.
