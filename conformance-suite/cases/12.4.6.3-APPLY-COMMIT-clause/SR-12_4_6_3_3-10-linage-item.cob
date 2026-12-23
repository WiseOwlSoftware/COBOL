*>--- conformance-case
*> id: SR-12_4_6_3_3-10-linage-item
*> rules: [SR-12.4.6.3.3-10]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR10 excludes a based item referenced by a clause of the file's description as it does one the clause names. The LINAGE
*> clause names a based item here. Refused; a compiler that screens the listed items alone fails.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC14.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "a11.dat".
I-O-CONTROL.
    APPLY COMMIT ON F.
DATA DIVISION.
FILE SECTION.
FD F LINAGE IS LN LINES.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 LN PIC 99 BASED.
PROCEDURE DIVISION.
    STOP RUN.
