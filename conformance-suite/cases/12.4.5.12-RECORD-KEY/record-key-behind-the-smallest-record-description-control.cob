*>--- conformance-case
*> id: record-key-behind-the-smallest-record-description-control
*> rules: [SR-12.4.5.12.3-4, 2014-SR-12.4.4.11.2-4, 2002-SR-12.3.4.12.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of record-key-behind-the-smallest-record-description: R1 has 16 bytes, and K ends at the last of them.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12KSRK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "M12KSRK.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS K.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE.
01 R1 PIC X(16).
01 R2.
    05 H PIC X(14).
    05 K PIC X(2).
    05 T PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
