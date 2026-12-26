*>--- conformance-case
*> id: boolean_shift_by_more_than_its_length
*> rules: [GR-8.8.2-8]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:8.8.2 GR8: "If the second operand is greater than 1, the boolean shift operation is repeated until the number of
*> iterations equals the number specified in the second operand."
*> A has four boolean positions, 1100, and is shifted by 5 and by 11. Four circular shifts give A again, so 5 give what
*> 1 gives and 11 what 3 give: left 1001 and 0110, right 0110 and 1001. A shift that is not circular leaves zeros only.
*> Fails if the number of iterations is held to the length of the first operand, or if the value is cut at the second
*> operand in one step.
IDENTIFICATION DIVISION.
PROGRAM-ID. BSHLONG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 1(4) VALUE B"1100".
01 R PIC 1(4).
01 RX PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R = A B-SHIFT-LC 5
    MOVE R TO RX
    DISPLAY "LC 5 " RX
    COMPUTE R = A B-SHIFT-RC 5
    MOVE R TO RX
    DISPLAY "RC 5 " RX
    COMPUTE R = A B-SHIFT-LC 11
    MOVE R TO RX
    DISPLAY "LC 11 " RX
    COMPUTE R = A B-SHIFT-RC 11
    MOVE R TO RX
    DISPLAY "RC 11 " RX
    COMPUTE R = A B-SHIFT-L 5
    MOVE R TO RX
    DISPLAY "L 5 " RX
    COMPUTE R = A B-SHIFT-R 5
    MOVE R TO RX
    DISPLAY "R 5 " RX
    STOP RUN.
