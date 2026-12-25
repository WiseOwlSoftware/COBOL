*>--- conformance-case
*> id: same-area-file-in-two-sort-areas-control
*> rules: [SR-12.4.6.4.3-10, 2014-SR-12.4.6.2-10, 2002-SR-12.3.6.2-10, SR-12.4.6.4.3-7,
*>    2002-SR-12.3.6.2-7, 2014-SR-12.4.6.2-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of same-area-file-in-two-sort-areas:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. SAF2SAK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "saf2sk1.dat".
    SELECT F2 ASSIGN TO "saf2sk2.dat".
    SELECT S1 ASSIGN TO "saf2sk3.dat".
    SELECT S2 ASSIGN TO "saf2sk4.dat".
I-O-CONTROL.
    SAME AREA FOR F1 F2
    SAME SORT AREA FOR S1 F1 F2
    SAME SORT AREA FOR S2 F1 F2.
DATA DIVISION.
FILE SECTION.
FD F1.
01 F1-REC PIC X(6).
FD F2.
01 F2-REC PIC X(6).
SD S1.
01 S1-REC PIC X(6).
SD S2.
01 S2-REC PIC X(6).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
END PROGRAM SAF2SAK.
