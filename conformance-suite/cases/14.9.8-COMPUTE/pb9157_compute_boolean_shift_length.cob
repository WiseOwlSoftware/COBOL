*>--- conformance-case
*> id: pb9157_compute_boolean_shift_length
*> rules: [GR-14.9.8.4-3, GR-8.8.2-9, GR-8.8.2-10]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.8.2 GR9: the result of a shift has "the number of boolean
*> positions of the first item referenced in that operation"; GR10:
*> another operation has those "of the larger item referenced in that
*> operation". A literal counts in both, and COMPUTE stores the value
*> with that length (§2023:14.9.8.4 GR3).
*> DERIVATION. Z1 is 0, P2 is 01.
*> 1 B"0111" B-SHIFT-L 1: 1110.
*> 2 (Z1 B-OR B"0111") B-SHIFT-L 1: 0111 shifted, 1110.
*> 3 P2 B-OR (B"00111" B-SHIFT-L 1): 01000 or 01110 = 01110.
*> 4 (Z1 B-OR B"0111") B-SHIFT-LC 2: 0111 rotated by two, 1101. A
*>   value cut to the one position of Z1 would be 0 at each line.
PROGRAM-ID. P9157S.
DATA DIVISION. WORKING-STORAGE SECTION.
01 Z1 PIC 1 VALUE B"0".
01 P2 PIC 1(2) VALUE B"01".
01 R8 PIC 1(8).
PROCEDURE DIVISION.
    COMPUTE R8 = B"0111" B-SHIFT-L 1. DISPLAY "1 " R8.
    COMPUTE R8 = (Z1 B-OR B"0111") B-SHIFT-L 1. DISPLAY "2 " R8.
    COMPUTE R8 = P2 B-OR (B"00111" B-SHIFT-L 1). DISPLAY "3 " R8.
    COMPUTE R8 = (Z1 B-OR B"0111") B-SHIFT-LC 2. DISPLAY "4 " R8.
    STOP RUN.
END PROGRAM P9157S.
