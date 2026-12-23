*>--- conformance-case
*> id: pb8210-select-when-subscript-not-literal
*> rules: [SR-13.18.51.3-4, 2002-SR-13.16.49.2-4, 2014-SR-13.18.51.2-4]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8210. §2002:13.16.49.2 SR4 (§2014:13.18.51.2 SR4, §2023:13.18.51.3 SR4): the conditional variables shall be "defined
*> at the same position in the record", and the element an item selects at execution has no such position. The subscript is a data
*> item. REFUSED; control pb8210_select_when_subscripted, whose subscripts are literals.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8210RD.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8210rd.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F CODE-SET IS AL.
01 RA SELECT WHEN CA (IX).
    05 PA PIC X.
    05 TA PIC X OCCURS 3 TIMES.
        88 CA VALUE "A".
01 RB SELECT WHEN CB.
    05 PB PIC XX.
    05 TB PIC X.
        88 CB VALUE "B".
    05 QB PIC X.
WORKING-STORAGE SECTION.
01 IX PIC 9 VALUE 2.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK".
    STOP RUN.
