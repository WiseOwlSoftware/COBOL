*>--- conformance-case
*> id: inspect_replacing_first_repeated
*> rules: [GR-14.9.22.4-17, GR-14.9.22.4-16, GR-14.9.22.4-8]
*> accept: {from: 2023}
*> source-format: free
*>---
*> 14.9.22.4 GR17 d): FIRST replaces the leftmost occurrence, or with BACKWARD the rightmost, and "applies to each
*> successive specification of the FIRST phrase regardless of the value of literal-1". GR17 a): CHARACTERS replaces each
*> character no earlier operand matched.
*> ABAB, FIRST A BY 1, A BY 2 (transitive), FIRST B BY 3: position 1 -> 1, 2 -> 3, 3 -> 2, 4 stays: 132B.
*> BACKWARD FIRST "A" BY "1" on ABAB: AB1B. ALL "B" BY "x" CHARACTERS BY "-" AFTER "A": A at 1 stays: Ax-x.
IDENTIFICATION DIVISION.
PROGRAM-ID. INSFST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(4).
PROCEDURE DIVISION.
    MOVE "ABAB" TO W
    INSPECT W REPLACING FIRST "A" BY "1" "A" BY "2" FIRST "B" BY "3"
    DISPLAY W
    MOVE "ABAB" TO W
    INSPECT BACKWARD W REPLACING FIRST "A" BY "1"
    DISPLAY W
    MOVE "ABAB" TO W
    INSPECT W REPLACING ALL "B" BY "x" CHARACTERS BY "-" AFTER "A"
    DISPLAY W
    STOP RUN.
