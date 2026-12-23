*>--- conformance-case
*> id: pb8210-select-when-subscript-position
*> rules: [SR-13.18.51.3-4, 2002-SR-13.16.49.2-4, 2014-SR-13.18.51.2-4]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8210. §2002:13.16.49.2 SR4 (§2014:13.18.51.2 SR4, §2023:13.18.51.3 SR4): "For a given file description entry, all
*> instances of condition-name-1 shall be associated with a conditional variable defined at the same position in the record, with
*> the same usage, and with the same size." TA (3) is the fourth character of its record and TB the third. REFUSED; control
*> pb8210_select_when_subscripted. Fails if the subscript is left out of the position.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8210RE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8210re.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F CODE-SET IS AL.
01 RA SELECT WHEN CA (3).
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
