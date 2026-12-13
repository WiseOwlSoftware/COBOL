*>--- conformance-case
*> id: format_record_less_slice_code_set_declarative
*> rules: [GR-13.18.24.4-2, GR-13.18.13.4-6, GR-13.18.24.4-9, GR-9.1.13.4-1]
*> accept: {from: 2023}
*> constructs: [format-clause-2002]
*> source-format: free
*> portable: unverified
*>---
*> format_record_less_slice_code_set_statuses with a USE AFTER STANDARD ERROR PROCEDURE declarative for the file and slices of a run-time length
*> (8.4.3.3.4 GR5: a reference-modified operand is one item whatever its bounds). The WRITE of a slice holding E9 hex, which STANDARD-1 has no code
*> for (13.18.13.4 GR6), is unsuccessful with status 91 and executes the declarative (14.9.49.4 GR6 a), and control returns after the WRITE (GR7); the
*> READ INTO a slice with no AT END phrase that finds no next record (9.1.13.4 GR1: status 10) executes the declarative too, and leaves the slice as
*> it was. Why it can fail: the declarative skipped, or run for a successful WRITE or READ.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTRMCD.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET ISO646 IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTRMCD.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER DATA CODE-SET IS ISO646.
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 WS-T PIC X(6).
01 WS-IN PIC X(6) VALUE ALL ".".
01 WS-N PIC 9 VALUE 3.
PROCEDURE DIVISION.
DECLARATIVES.
F-ERR SECTION.
    USE AFTER STANDARD ERROR PROCEDURE ON F.
F-ERR-1.
    DISPLAY "DECLARATIVE " FS.
END DECLARATIVES.
MAIN SECTION.
MAIN-1.
    MOVE X"5841E9424359" TO WS-T.
    OPEN OUTPUT F.
    WRITE FILE F FROM WS-T(2:WS-N).
    DISPLAY "WRITE " FS.
    MOVE "XABCDY" TO WS-T.
    WRITE FILE F FROM WS-T(2:WS-N).
    DISPLAY "WRITE AGAIN " FS.
    CLOSE F.
    OPEN INPUT F.
    READ F INTO WS-IN(2:WS-N).
    DISPLAY "READ " FS " [" WS-IN "]".
    READ F INTO WS-IN(2:WS-N).
    DISPLAY "READ AT END " FS " [" WS-IN "]".
    CLOSE F.
    STOP RUN.
