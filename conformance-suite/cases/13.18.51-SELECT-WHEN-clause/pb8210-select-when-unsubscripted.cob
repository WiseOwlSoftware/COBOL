*>--- conformance-case
*> id: pb8210-select-when-unsubscripted
*> rules: [FMT-13.18.51.2, 2002-FMT-13.16.49.1, 2014-FMT-13.18.51.1, SR-8.4.2.3.3-5, 2002-SR-8.4.1.2.2-5, 2014-SR-8.4.1.2.2-5]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8210. §2002:8.4.1.2.2 SR5 (§2014:8.4.1.2.2 SR5, §2023:8.4.2.3.3 SR5): "Each table element reference shall be
*> subscripted except when such reference appears" in one of the places the rule lists, and a SELECT WHEN clause is not in the
*> list. The variable of CA is a table element. REFUSED; control pb8210_select_when_subscripted.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8210RC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8210rc.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F CODE-SET IS AL.
01 RA SELECT WHEN CA.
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
