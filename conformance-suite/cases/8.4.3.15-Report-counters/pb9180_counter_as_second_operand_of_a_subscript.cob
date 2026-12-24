*>--- conformance-case
*> id: pb9180_counter_as_second_operand_of_a_subscript
*> rules: [SR-8.4.3.15.3-1, 2014-SR-8.4.2.15.2-1, 2002-SR-8.4.2.14.2-1, SR-8.4.3.14.3-1,
*>    2014-SR-8.4.2.14.2-1, 2002-SR-8.4.2.13.2-1]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:8.4.3.15.3 SR1 (§2014:8.4.2.15.2 SR1, §2002:8.4.2.14.2 SR1): "In the procedure division, PAGE-COUNTER and
*> LINE-COUNTER may be referenced in any context where an integer data item may appear." A subscript is
*> arithmetic-expression-1 (§2023:8.4.2.3.2), so N + PAGE-COUNTER is one, and so is a LINAGE-COUNTER term, "a temporary
*> unsigned integer data item of class and category numeric" (§2023:8.4.3.14.4 GR1).
*> Values: OPEN OUTPUT sets LINAGE-COUNTER to 1 (§2023:13.18.34.4 GR7), INITIATE sets PAGE-COUNTER to 1 and LINE-COUNTER
*> to 0 (§2023:8.4.3.15.4 GR2, GR3). N is 2.
*>   1 N + PAGE-COUNTER = 3 -> C          2 N - LINAGE-COUNTER = 1 -> A
*>   3 2 + LINAGE-COUNTER = 3 -> C        4 LINE-COUNTER + PAGE-COUNTER = 1 -> A
*>   5 LINAGE-COUNTER + LINAGE-COUNTER = 2 -> B
*>   6 N + PAGE-COUNTER OF R1 = 3 -> C    7 the same expression as a reference modifier: A(3:1) -> C
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9180A.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRF ASSIGN TO "pb9180p.dat" ORGANIZATION SEQUENTIAL.
    SELECT RPF ASSIGN TO "pb9180r.dat" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD PRF LINAGE IS 20 LINES.
01 PR PIC X(20).
FD RPF REPORT IS R1.
WORKING-STORAGE SECTION.
01 N PIC 9(2) VALUE 2.
01 A PIC X(8) VALUE "ABCDEFGH".
01 T VALUE "ABCDEFGH".
   05 E PIC X OCCURS 8 INDEXED BY IX.
REPORT SECTION.
RD R1 PAGE LIMIT 20.
01 D1 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC 99 SOURCE LINE-COUNTER.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT PRF RPF
    INITIATE R1
    DISPLAY "1 " E(N + PAGE-COUNTER)
    DISPLAY "2 " E(N - LINAGE-COUNTER)
    DISPLAY "3 " E(2 + LINAGE-COUNTER)
    DISPLAY "4 " E(LINE-COUNTER + PAGE-COUNTER)
    DISPLAY "5 " E(LINAGE-COUNTER + LINAGE-COUNTER)
    DISPLAY "6 " E(N + PAGE-COUNTER OF R1)
    DISPLAY "7 " A(N + PAGE-COUNTER : 1)
    TERMINATE R1
    CLOSE PRF RPF
    STOP RUN.
