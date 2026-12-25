*>--- conformance-case
*> id: same-file-name-1-external-control
*> rules: [SR-12.4.6.4.3-3, 2014-SR-12.4.6.2-3, 2002-SR-12.3.6.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of same-file-name-1-external:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFN1EXK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "sfn1ek1.dat".
    SELECT F2 ASSIGN TO "sfn1ek2.dat".
I-O-CONTROL.
    SAME RECORD AREA FOR F2 F1.
DATA DIVISION.
FILE SECTION.
FD F1.
01 F1-REC PIC X(6).
FD F2.
01 F2-REC PIC X(6).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
END PROGRAM SFN1EXK.
