*>--- conformance-case
*> id: pb9335-code-set-ucs4-selected-mixed-usage
*> rules: [DOC-A.3-27, GR-13.18.13.4-2]
*> source-format: free
*>---
*> docs/conformance/2/DOC-A.3-27.md: a record that also holds items of another usage has them at a place on the medium that depends on the entry, so the set is not provided.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9335R3.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET NAT-SET FOR NATIONAL IS UCS-4.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "pb9335r3.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F1 CODE-SET FOR NATIONAL IS NAT-SET.
01 REC-A SELECT WHEN IS-A.
    05 A-KEY PIC X.
        88 IS-A VALUE "A".
    05 A-TXT PIC N(2).
WORKING-STORAGE SECTION.
01 W PIC N(2).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "NOT REFUSED".
    STOP RUN.
