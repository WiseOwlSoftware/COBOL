*>--- conformance-case
*> id: pb7999_lists_read_by_the_declarations
*> rules: [SR-8.4.3.2.3-8, SR-8.4.2.3.3-2, 2002-SR-8.4.2.2.2-6, 2002-SR-8.4.1.2.2-2,
*>    2014-SR-8.4.2.2.2-8, 2014-SR-8.4.1.2.2-2]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.4.2.3.3 SR2: a subscript may follow only an item whose entry "shall contain an OCCURS clause or shall be subordinate
*> to" one that does. A, B and C are no table elements, so a "(" after one of them begins the next item of the list, which goes on to
*> its own end; W is a table, so W (B) is one item. A = 4, B = 3, C = 1, W = 1 2 3 4 5. The last three lines are subscript lists.
*>   SUM (A (B - 1) * 2)      4, 2 * 2          8     SUM (A IN G (B - 1) * 2)  the same           8
*>   SUM (A + C (- B) + 1)    5, -2             3     SUM (A (B) (C) * 2)       4, 3, 2            9
*>   SUM (A (B) * 2 C (B) ** 2) 4, 6, 1, 9     20     SUM (W (B) (C) * 2)       3, 2               5
*>   SUM (A (W (B)) * 2)      4, 6             10     SUM (A (B - 1) / 2)       4, 1               5
*>   MOD (A (B - 1) * 3)      4 mod 6           4     MAX (B (C) * 9) inside    4, 9 + 1          14
*>   E (A (B - 1) * 2) = E (4, 4) = 17;  E (A + C (B - 1)) = E (5, 2) = 23;  E (A + C (B - C)) = E (5, 2) = 23
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7999LS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G. 02 A PIC 9 VALUE 4. 02 C PIC 9 VALUE 1.
01 B PIC S9 VALUE 3.
01 T. 02 R OCCURS 5. 03 E PIC 9(2) OCCURS 5.
01 V. 02 W PIC 9 OCCURS 5.
01 X PIC Z9.
PROCEDURE DIVISION.
    MOVE 17 TO E(4 4) MOVE 23 TO E(5 2) MOVE "12345" TO V.
    COMPUTE X = FUNCTION SUM (A (B - 1) * 2) DISPLAY X
    COMPUTE X = FUNCTION SUM (A IN G (B - 1) * 2) DISPLAY X
    COMPUTE X = FUNCTION SUM (A + C (- B) + 1) DISPLAY X
    COMPUTE X = FUNCTION SUM (A (B) (C) * 2) DISPLAY X
    COMPUTE X = FUNCTION SUM (A (B) * 2 C (B) ** 2) DISPLAY X
    COMPUTE X = FUNCTION SUM (W (B) (C) * 2) DISPLAY X
    COMPUTE X = FUNCTION SUM (A (W (B)) * 2) DISPLAY X
    COMPUTE X = FUNCTION SUM (A (B - 1) / 2) DISPLAY X
    COMPUTE X = FUNCTION MOD (A (B - 1) * 3) DISPLAY X
    COMPUTE X = FUNCTION SUM (A (FUNCTION MAX (B (C) * 9)) + 1) DISPLAY X
    DISPLAY E(A (B - 1) * 2)
    DISPLAY E(A + C (B - 1))
    DISPLAY E(A + C (B - C))
    STOP RUN.
