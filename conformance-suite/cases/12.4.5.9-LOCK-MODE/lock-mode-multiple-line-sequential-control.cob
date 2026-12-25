*>--- conformance-case
*> id: lock-mode-multiple-line-sequential-control
*> rules: [SR-12.4.5.9.3-2]
*> accept: {from: 2023}
*> requires: [A.4.7]
*> source-format: free
*>---
*> The control of lock-mode-multiple-line-sequential: LOCK ON RECORD without the word MULTIPLE.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12LMLK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "M12LMLK.DAT" ORGANIZATION IS LINE SEQUENTIAL
        LOCK MODE IS MANUAL WITH LOCK ON RECORD.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
