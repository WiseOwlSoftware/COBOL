*>--- conformance-case
*> id: same-area-only-its-second-file-in-record-area-control
*> rules: [SR-12.4.6.4.3-9, 2014-SR-12.4.6.2-9, 2002-SR-12.3.6.2-9]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The control of same-area-only-its-second-file-in-record-area: the record-area clause names F1 too.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7ESAK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "P7ESAK1.DAT".
    SELECT F2 ASSIGN TO "P7ESAK2.DAT".
    SELECT F3 ASSIGN TO "P7ESAK3.DAT".
I-O-CONTROL.
    SAME AREA FOR F1 F2
    SAME RECORD AREA FOR F1 F2 F3.
DATA DIVISION.
FILE SECTION.
FD F1.
01 F1-REC PIC X(6).
FD F2.
01 F2-REC PIC X(6).
FD F3.
01 F3-REC PIC X(6).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
