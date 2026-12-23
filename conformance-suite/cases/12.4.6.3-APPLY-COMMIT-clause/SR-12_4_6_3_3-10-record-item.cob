*>--- conformance-case
*> id: SR-12_4_6_3_3-10-record-item
*> rules: [SR-12.4.6.3.3-10]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR10 excludes a based item referenced by a clause of the file's description as it does one the clause names. The RECORD
*> clause names a based item here. Refused; a compiler that screens the listed items alone fails.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC15.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "a11.dat" FILE STATUS IS FS.
I-O-CONTROL.
    APPLY COMMIT ON F.
DATA DIVISION.
FILE SECTION.
FD F RECORD VARYING FROM 1 TO 4 DEPENDING ON RL.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 BG BASED. 05 RL PIC 9.
01 FS PIC XX.
PROCEDURE DIVISION.
    STOP RUN.
