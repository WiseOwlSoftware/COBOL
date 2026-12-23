*>--- conformance-case
*> id: pb8210-select-when-subscript-range
*> rules: [FMT-13.18.51.2, 2002-FMT-13.16.49.1, 2014-FMT-13.18.51.1, GR-8.4.2.3.4-2, 2014-GR-8.4.1.2.3-2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8210. The table of TA has occurrences 1 to 3, and the clause writes the literal subscript 4, which selects none of
*> them (§2002:8.4.1.2.3 GR2, §2014:8.4.1.2.3 GR2, §2023:8.4.2.3.4 GR2). REFUSED; control pb8210_select_when_subscripted.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8210RG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8210rg.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F CODE-SET IS AL.
01 RA SELECT WHEN CA (4).
    05 PA PIC X.
    05 TA PIC X OCCURS 3 TIMES.
        88 CA VALUE "A".
01 RB SELECT WHEN CB.
    05 PB PIC XX.
    05 TB PIC X.
        88 CB VALUE "B".
    05 QB PIC X.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK".
    STOP RUN.
