*>--- conformance-case
*> id: pb8210-select-when-reference-modified
*> rules: [FMT-13.18.51.2, 2002-FMT-13.16.49.1, 2014-FMT-13.18.51.1]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8210. The clause prints condition-name-1, a user-defined word with its qualifiers and subscripts (§2002:5.1.3,
*> §2014:5.2.3, §2023:5.2.4), and §2002:8.4.2.3.2 SR5 allows reference modification "anywhere an identifier referencing a data
*> item of class alphanumeric, boolean, or national is permitted". A condition-name is no data item. REFUSED; control
*> pb8210_select_when_subscripted.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8210RH.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8210rh.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F CODE-SET IS AL.
01 RA SELECT WHEN CA (2).
    05 PA PIC X.
    05 TA PIC X OCCURS 3 TIMES.
        88 CA VALUE "A".
01 RB SELECT WHEN CB (1:1).
    05 PB PIC XX.
    05 TB PIC X.
        88 CB VALUE "B".
    05 QB PIC X.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK".
    STOP RUN.
