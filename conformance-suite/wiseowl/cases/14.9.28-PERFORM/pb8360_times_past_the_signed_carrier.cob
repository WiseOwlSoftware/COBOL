*>--- conformance-case
*> id: pb8360_times_past_the_signed_carrier
*> rules: [GR-14.9.28.4-9, 2014-GR-14.9.27.3-9, 2002-GR-14.8.27.3-7, DOC-A.1-208]
*> accept: {from: 2002}
*> source-format: free
*>---
*> kb/Work PB8360 - "the specified set of statements is performed the number of times specified by integer-1 or by
*> the value of the data item referenced by identifier-1" (§2023:14.9.28.4 GR9). HIGHEST-ALGEBRAIC of an
*> unsigned COMP-5 item of 16 bytes is 2 ** 128 - 1 (DOC-A.1-208), known when the program is compiled and past
*> the signed 128-bit integer. The body leaves the loop at its third execution, so each leg shows 3; it fails when
*> the count does not compile, or when it wraps to a negative one, which performs nothing (0).
*>   A  the highest value of U                   B  the control, the highest value of a 31-digit DISPLAY item
*>   C  a WRITE whose ADVANCING count is the same value compiles; it is not executed
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8360TIM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRTF ASSIGN TO "PB8360T.TXT".
DATA DIVISION.
FILE SECTION.
FD PRTF.
01 PRTR PIC X(10).
WORKING-STORAGE SECTION.
01 U PIC 9(31) COMP-5.
01 D PIC 9(31).
01 K PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN.
    PERFORM FUNCTION HIGHEST-ALGEBRAIC(U) TIMES
        ADD 1 TO K
        IF K = 3 EXIT PERFORM END-IF
    END-PERFORM
    DISPLAY "A " K
    MOVE 0 TO K
    PERFORM FUNCTION HIGHEST-ALGEBRAIC(D) TIMES
        ADD 1 TO K
        IF K = 3 EXIT PERFORM END-IF
    END-PERFORM
    DISPLAY "B " K
    IF K = 9
        WRITE PRTR AFTER ADVANCING FUNCTION HIGHEST-ALGEBRAIC(U) LINES
    END-IF
    DISPLAY "C"
    STOP RUN.
