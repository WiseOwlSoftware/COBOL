*>--- conformance-case
*> id: SR-12_4_6_3_3-2-report-file-control
*> rules: [SR-12.4.6.3.3-2, GR-9.1.18.2-p1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.11]
*> source-format: free
*>---
*> The control of SR-12_4_6_3_3-2-report-file: the clause names a
*> data item, which it may.
IDENTIFICATION DIVISION.
PROGRAM-ID. FXC16K.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "a13.dat".
I-O-CONTROL.
    APPLY COMMIT ON W.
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
