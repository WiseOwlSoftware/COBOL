*>--- conformance-case
*> id: when_phrases_of_the_output_and_extend_modes
*> rules: [GR-14.9.28.4-17]
*> accept: {from: 2023}
*> requires: [A.3-34, A.3-46]
*> source-format: free
*>---
*> §2023:14.9.28.4 GR17: "The rules for determining a match are specified in General rules 3a to 3g of the USE
*> statement." Rule 3 b) takes the criteria of its General rule 6: OUTPUT is for "any file open in the output mode",
*> EXTEND for "any file open in the extend mode" (§2023:14.9.49.4 GR6 c, e).
*> F is an indexed file in the sequential access mode. Its first record has the key K5, so the WRITE of K3 is an invalid
*> key condition with the I-O status 21 (§2023:9.1.13.5 GR1), which is not fatal. The WRITE has no INVALID KEY phrase. In
*> A the file is open in the output mode, in B in the extend mode; phrases that name the other modes stand before the one
*> that matches. "If the exception condition was nonfatal, execution continues with an implicit CONTINUE statement
*> immediately following the statement" (§2023:14.9.28.4 GR20).
*> Fails if the match knows the modes INPUT and I-O only, or takes one mode for the other.
>>TURN EC-I-O CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. WHENOUTX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "whenoutx.dat" ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
        RECORD KEY IS F-KEY FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC.
   05 F-KEY PIC X(2).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "K5" TO F-KEY
    WRITE F-REC
    PERFORM
        MOVE "K3" TO F-KEY
        WRITE F-REC
        DISPLAY "A AFTER THE WRITE"
    WHEN EXCEPTION INPUT
        DISPLAY "A WHEN INPUT: WRONG"
    WHEN EXCEPTION I-O
        DISPLAY "A WHEN I-O: WRONG"
    WHEN EXCEPTION EXTEND
        DISPLAY "A WHEN EXTEND: WRONG"
    WHEN EXCEPTION OUTPUT
        DISPLAY "A WHEN OUTPUT " ST
    END-PERFORM
    CLOSE F
    OPEN EXTEND F
    PERFORM
        MOVE "K3" TO F-KEY
        WRITE F-REC
        DISPLAY "B AFTER THE WRITE"
    WHEN EXCEPTION INPUT
        DISPLAY "B WHEN INPUT: WRONG"
    WHEN EXCEPTION I-O
        DISPLAY "B WHEN I-O: WRONG"
    WHEN EXCEPTION OUTPUT
        DISPLAY "B WHEN OUTPUT: WRONG"
    WHEN EXCEPTION EXTEND
        DISPLAY "B WHEN EXTEND " ST
    END-PERFORM
    CLOSE F
    STOP RUN.
