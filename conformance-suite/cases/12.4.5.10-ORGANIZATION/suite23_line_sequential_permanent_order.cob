*>--- conformance-case
*> id: suite23_line_sequential_permanent_order
*> rules: [GR-12.4.5.10.3-2]
*> accept: {from: 2023}
*> requires: [A.3-34]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.10.3 GR2: "The LINE SEQUENTIAL phrase specifies that the file organization is line sequential. Line
*> sequential organization is a permanent logical file structure in which a record is identified by a
*> predecessor-successor relationship established when the record is placed into the file. Each record in a line
*> sequential file is terminated by an implementor-defined line delimiter. The range of allowable characters in a line
*> sequential file is implementor-defined."
*> The records "9 Z", "1 A" and "5" are placed in the file, and after a CLOSE the record "0 LAST ONE" by OPEN
*> EXTEND. Two openings each give the four back in the order of the placing, one record for each READ, whatever
*> their contents and lengths: a delimiter separates them. What the delimiter is, and which characters other than
*> these letters, digits and spaces may be in a record, is the implementor's.
*> Fails if the records are put in another order, if two of them run together or if one is cut in two, or if a
*> second opening finds other records.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23LSPO.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23LSPO.DAT" ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(10).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "9 Z" TO F-REC
    WRITE F-REC
    MOVE "1 A" TO F-REC
    WRITE F-REC
    MOVE "5" TO F-REC
    WRITE F-REC
    CLOSE F
    OPEN EXTEND F
    MOVE "0 LAST ONE" TO F-REC
    WRITE F-REC
    CLOSE F
    PERFORM READ-ALL 2 TIMES
    STOP RUN.
READ-ALL.
    OPEN INPUT F
    PERFORM 4 TIMES
        READ F AT END MOVE "NO RECORD" TO F-REC END-READ
        DISPLAY "(" F-REC ") " ST
    END-PERFORM
    READ F AT END DISPLAY "AT END " ST END-READ
    CLOSE F.
