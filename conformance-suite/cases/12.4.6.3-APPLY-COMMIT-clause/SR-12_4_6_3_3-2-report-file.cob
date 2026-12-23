*>--- conformance-case
*> id: SR-12_4_6_3_3-2-report-file
*> rules: [SR-12.4.6.3.3-2]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR2: "File-name-1 shall not represent a sort-merge file, nor a file used by report writer." The report file. Refused;
*> SR-12_4_6_3_3-2 is the sort-merge file.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC16.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "a13.dat".
I-O-CONTROL.
    APPLY COMMIT ON F.
DATA DIVISION.
FILE SECTION.
FD F REPORT IS RP.
WORKING-STORAGE SECTION.
01 W PIC X.
REPORT SECTION.
RD RP.
01 TYPE DE. 05 LINE PLUS 1 COLUMN 1 PIC X SOURCE W.
PROCEDURE DIVISION.
    STOP RUN.
