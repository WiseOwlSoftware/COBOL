*>--- conformance-case
*> id: set_index_up_by_one_value_for_all
*> rules: [2002-GR-14.8.35.3-3, 2002-FMT-14.8.35.1]
*> accept: [2002]
*> source-format: free
*>---
*> §2002:14.8.35.3 GR3: "The following occurs for each recurrence of index-name-3. Each time, the value of
*> arithmetic-expression-2 is used as it was at the beginning of the execution of the statement".
*> The function SIUNXT returns 1 at its first activation, 2 at its second. The SET statement names two indexes:
*> both advance from 1 by the value 1. The second SET statement decrements both by the item N, which is 1.
*> A compiler that evaluates the expression for each index sets the second one to 3.
IDENTIFICATION DIVISION.
FUNCTION-ID. SIUNXT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 0.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION RETURNING R.
P1.
    ADD 1 TO K
    MOVE K TO R
    GOBACK.
END FUNCTION SIUNXT.
IDENTIFICATION DIVISION.
PROGRAM-ID. SIUMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION SIUNXT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 1.
01 T1.
   05 E1 PIC X OCCURS 5 INDEXED BY IX1.
01 T2.
   05 E2 PIC X OCCURS 5 INDEXED BY IX2.
PROCEDURE DIVISION.
M-P.
    MOVE "ABCDE" TO T1 T2
    SET IX1 IX2 TO 1
    SET IX1 IX2 UP BY FUNCTION SIUNXT
    DISPLAY "UP " E1 (IX1) E2 (IX2)
    SET IX1 IX2 DOWN BY N
    DISPLAY "DOWN " E1 (IX1) E2 (IX2)
    STOP RUN.
END PROGRAM SIUMAIN.
