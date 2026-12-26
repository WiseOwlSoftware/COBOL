*>--- conformance-case
*> id: table_value_carries_over_two_dimensions
*> rules: [2002-GR-13.16.61.3-12, 2014-GR-13.18.63.3-12, GR-13.18.63.4-12]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.63.4 GR12 (§2014:13.18.63.3 GR12, §2002:13.16.61.3 GR12): when a subscript is at its maximum prior
*> to incrementing it, "that subscript is set to 1 and the subscript for the next most inclusive dimension of the
*> table is incremented by 1". From (1 2 1) the elements are (1 2 1) and (1 2 2); then the third subscript is at
*> its maximum and is set to 1, the second is at its maximum too and is set to 1, and the first is incremented: C
*> is (2 1 1), D (2 1 2), E (2 2 1), F (2 2 2). A compiler that tests the last subscript alone goes from (1 2 2) to
*> (1 3 1). The elements before (1 2 1) have no value and are not shown.
IDENTIFICATION DIVISION.
PROGRAM-ID. TVCARRY3.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 A OCCURS 2 TIMES.
      10 B OCCURS 2 TIMES.
         15 C PIC X OCCURS 2 TIMES
            VALUES ARE "A" "B" "C" "D" "E" "F" FROM (1 2 1).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "1 2 " C (1 2 1) C (1 2 2)
    DISPLAY "2 1 " C (2 1 1) C (2 1 2)
    DISPLAY "2 2 " C (2 2 1) C (2 2 2)
    STOP RUN.
