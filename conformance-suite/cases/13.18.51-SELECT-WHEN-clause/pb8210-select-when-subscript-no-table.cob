*>--- conformance-case
*> id: pb8210-select-when-subscript-no-table
*> rules: [FMT-13.18.51.2, 2002-FMT-13.16.49.1, 2014-FMT-13.18.51.1, SR-8.4.2.3.3-2, 2002-SR-8.4.1.2.2-2, 2014-SR-8.4.1.2.2-2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8210. §2002:8.4.1.2.2 SR2 (§2014:8.4.1.2.2 SR2, §2023:8.4.2.3.3 SR2): with a subscript, the description of "the
*> conditional variable associated with qualified-condition-name-1 shall contain an OCCURS clause or shall be subordinate to a
*> data description entry that contains an OCCURS clause". TB is no table element. REFUSED; control
*> pb8210_select_when_subscripted.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8210RF.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8210rf.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F CODE-SET IS AL.
01 RA SELECT WHEN CA (2).
    05 PA PIC X.
    05 TA PIC X OCCURS 3 TIMES.
        88 CA VALUE "A".
01 RB SELECT WHEN CB (1).
    05 PB PIC XX.
    05 TB PIC X.
        88 CB VALUE "B".
    05 QB PIC X.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK".
    STOP RUN.
