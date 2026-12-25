*>--- conformance-case
*> id: start_length_noninteger_and_negative
*> rules: [2002-GR-14.8.37.3-14, 2002-FMT-14.8.37.1]
*> accept: [2002]
*> source-format: free
*>---
*> §2002:14.8.37.3 GR14: "If arithmetic-expression-1 does not evaluate to a positive non-zero integer that is
*> less than or equal to the length of the associated key, the I-O status value" is set "to '23', the invalid key
*> condition exists, and the execution of the START statement is unsuccessful."
*> The key begins with ABC. The length 3 / 2 is not an integer and 3 - 5 is negative; with 3 the statement is
*> successful.
*> A compiler that cuts 1.5 to 1 finds the record.
IDENTIFICATION DIVISION.
PROGRAM-ID. STLNN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "stlnn.dat" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC RECORD KEY IS K FILE STATUS IS S.
DATA DIVISION.
FILE SECTION.
FD F.
01 R.
   05 K PIC X(5).
WORKING-STORAGE SECTION.
01 S PIC XX.
01 N PIC 9 VALUE 3.
PROCEDURE DIVISION.
M-P.
    OPEN OUTPUT F
    MOVE "ABCDE" TO K
    WRITE R INVALID KEY DISPLAY "WRITE INVALID" END-WRITE
    CLOSE F
    OPEN INPUT F
    MOVE "ABCXX" TO K
    START F KEY IS EQUAL TO K WITH LENGTH N / 2
        INVALID KEY DISPLAY "1.5 INVALID KEY " S
        NOT INVALID KEY DISPLAY "1.5 FOUND " S
    END-START
    START F KEY IS EQUAL TO K WITH LENGTH N - 5
        INVALID KEY DISPLAY "-2 INVALID KEY " S
        NOT INVALID KEY DISPLAY "-2 FOUND " S
    END-START
    START F KEY IS EQUAL TO K WITH LENGTH N
        INVALID KEY DISPLAY "3 INVALID KEY " S
        NOT INVALID KEY DISPLAY "3 FOUND " S
    END-START
    CLOSE F
    STOP RUN.
