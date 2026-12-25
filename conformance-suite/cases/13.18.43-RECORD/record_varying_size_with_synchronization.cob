*>--- conformance-case
*> id: record_varying_size_with_synchronization
*> rules: [GR-13.18.43.4-8, 2014-GR-13.18.43.3-8, 2002-GR-13.16.41.3-8]
*> accept: {from: 2002}
*> requires: [A.3-15]
*> source-format: free
*>---
*> §2023:13.18.43.4 GR8: "The number of bytes associated with a record
*> description is determined by the sum of the number of bytes in all
*> elementary data items excluding redefinitions and renamings, plus any
*> implicit FILLER due to synchronization." The rule is §2014:13.18.43.3
*> GR8 and §2002:13.16.41.3 GR8.
*> How many bytes the implicit FILLER has is the implementor's; BYTE-LENGTH
*> counts them (§2023:15.14.4 RV3), and the size of the record written is
*> the same number. The last item, "end", stands behind the synchronized
*> items, so it is at the end of the bytes read. A compiler that leaves out
*> the FILLER in the size of the record has a smaller number and loses the
*> end.
IDENTIFICATION DIVISION.
PROGRAM-ID. RECSYNC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "recsync.dat" ORGANIZATION SEQUENTIAL.
    SELECT G ASSIGN TO "recsync.dat" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD  F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
01  R.
    05  A PIC X.
    05  B PIC S9(9) USAGE BINARY SYNCHRONIZED.
    05  C PIC X.
    05  D PIC S9(18) USAGE BINARY SYNCHRONIZED.
    05  E PIC X(3).
FD  G RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS DEPENDING ON L.
01  GR PIC X(100).
WORKING-STORAGE SECTION.
01  L PIC 999 VALUE 0.
01  N PIC 999.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE N = FUNCTION BYTE-LENGTH (R)
    OPEN OUTPUT F
    MOVE "a" TO A
    MOVE 1 TO B
    MOVE "c" TO C
    MOVE 2 TO D
    MOVE "end" TO E
    WRITE R
    CLOSE F
    OPEN INPUT G
    READ G AT END DISPLAY "NO RECORD" END-READ
    IF L = N DISPLAY "SIZE WITH THE FILLER" ELSE DISPLAY "SIZE WRONG" END-IF
    DISPLAY "LAST ITEM [" GR (L - 2:3) "]"
    CLOSE G
    STOP RUN.
