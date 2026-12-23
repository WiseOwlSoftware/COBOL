*>--- conformance-case
*> id: pb8210-select-when-ambiguous
*> rules: [FMT-13.18.51.2, 2002-FMT-13.16.49.1, 2014-FMT-13.18.51.1, SR-8.4.2.2.3-1, 2002-SR-8.4.1.1.2-1, 2014-SR-8.4.1.1.2-1]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8210. §2002:8.4.1.1.2 SR1 (§2014:8.4.1.1.2 SR1, §2023:8.4.2.2.3 SR1): uniqueness of a nonunique name "shall be
*> established through a sequence of qualifiers that precludes any ambiguity of reference". Two conditional variables of the file
*> declare CA, and the second clause writes CA alone. REFUSED; control pb8210_select_when_qualified, where each clause qualifies
*> the name. Fails if the clause takes the condition-name of its own record: no rule of the clause says so.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8210RA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8210ra.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F CODE-SET IS AL.
01 RA SELECT WHEN CA OF RA.
    05 KE PIC X.
        88 CA VALUE "A".
    05 FILLER PIC XXX.
01 RB SELECT WHEN CA.
    05 KE PIC X.
        88 CA VALUE "B".
    05 FILLER PIC XXX.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK".
    STOP RUN.
