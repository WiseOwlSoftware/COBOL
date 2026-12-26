*>--- conformance-case
*> id: rewrite-file-apply-commit-with-lock-control
*> rules: [SR-14.9.35.3-5]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-32, A.3-35, A.4.3, A.4.7, A.4.13]
*> source-format: free
*>---
*> The control of rewrite-file-apply-commit-with-lock: the same program without the WITH LOCK phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. RWFACLKC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "rwfaclk.dat" ORGANIZATION IS RELATIVE.
I-O-CONTROL.
    APPLY COMMIT ON F.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(3).
WORKING-STORAGE SECTION.
01 W PIC X(3) VALUE "NEW".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    WRITE F-REC FROM "OLD"
    CLOSE F
    OPEN I-O F
    READ F
    REWRITE FILE F FROM W
    CLOSE F
    OPEN INPUT F
    READ F
    DISPLAY F-REC
    CLOSE F
    STOP RUN.
