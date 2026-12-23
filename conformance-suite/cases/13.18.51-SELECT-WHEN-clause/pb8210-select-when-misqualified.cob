*>--- conformance-case
*> id: pb8210-select-when-misqualified
*> rules: [FMT-13.18.51.2, 2002-FMT-13.16.49.1, 2014-FMT-13.18.51.1, SR-8.4.2.2.3-4, 2002-SR-8.4.1.1.2-4, 2014-SR-8.4.1.1.2-4]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8210. §2002:8.4.1.1.2 SR4 (§2014:8.4.1.1.2 SR4, §2023:8.4.2.2.3 SR4): "For a condition-name, the hierarchy is that of
*> the associated conditional variable." CA is declared, but not in RB, the qualifier the first clause writes. REFUSED; control
*> pb8210_select_when_qualified. Fails if the qualifier is read and dropped.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8210RB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8210rb.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F CODE-SET IS AL.
01 RA SELECT WHEN CA OF RB.
    05 PA PIC XX.
    05 TA PIC X.
        88 CA VALUE "A".
    05 QA PIC X.
01 RB SELECT WHEN CB.
    05 PB PIC XX.
    05 TB PIC X.
        88 CB VALUE "B".
    05 QB PIC X.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK".
    STOP RUN.
