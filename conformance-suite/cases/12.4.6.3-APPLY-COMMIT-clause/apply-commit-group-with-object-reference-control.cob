*>--- conformance-case
*> id: apply-commit-group-with-object-reference-control
*> rules: [SR-12.4.6.3.3-7]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> The control of apply-commit-group-with-object-reference:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACGORK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON WS-CNT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WT IS TYPEDEF STRONG.
   05 WT-N PIC 9(4).
   05 WT-O USAGE OBJECT REFERENCE.
01 WS-CNT PIC 9(4) VALUE 0.
01 WS-GRP TYPE WT.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
END PROGRAM ACGORK.
