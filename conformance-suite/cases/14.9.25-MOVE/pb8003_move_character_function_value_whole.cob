*>--- conformance-case
*> id: pb8003_move_character_function_value_whole
*> rules: [GR-14.9.25.4-1, GR-14.9.13.4-3, 2014-GR-14.9.24.3-1,
*>    2014-GR-14.9.12.3-3, 2002-GR-14.8.24.3-1, 2002-GR-14.8.12.3-3]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> REVERSE returns "a character string of exactly the same length as argument-1" whose characters are those of argument-1 in reverse order, so its value has the
*> 40000 characters of W-IN, and the value is moved to each receiver (§2023:14.9.25.4 GR1, §2014:14.9.24.3 GR1, §2002:14.8.24.3 GR1) and compared as
*> a selection subject (§2023:14.9.13.4 GR3 a). The first two characters of W-IN differ from the others.
*> Why it can fail: an intermediate item with a limit below the length of the value cuts it, and the receiver is filled with spaces.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8003A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-IN PIC X(40000) VALUE ALL "x".
01 W-1 PIC X(40000).
01 W-2 PIC X(40000).
01 W-3 PIC X(40000).
PROCEDURE DIVISION.
MAIN.
    MOVE "zy" TO W-IN(1:2)
    MOVE FUNCTION REVERSE(W-IN) TO W-1
    DISPLAY "1 " W-1(39997:4)
    MOVE FUNCTION REVERSE(W-IN) TO W-2 W-3
    DISPLAY "2 " W-2(39997:4) " " W-3(39997:4)
    EVALUATE FUNCTION REVERSE(W-IN)
        WHEN W-1(1:39998) DISPLAY "3 NO"
        WHEN W-1 DISPLAY "3 EQUAL"
        WHEN OTHER DISPLAY "3 OTHER"
    END-EVALUATE
    STOP RUN.
