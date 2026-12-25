*>--- conformance-case
*> id: same-file-name-1-external
*> rules: [SR-12.4.6.4.3-3, 2014-SR-12.4.6.2-3, 2002-SR-12.3.6.2-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: same-file-name-1-external-control
*> source-format: free
*>---
*> §2023:12.4.6.4.3 SR3: "File-name-1 and file-name-2 shall not reference an external file connector." F2, the first
*> file-name of the clause, is an external file.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFN1EX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "sfn1ex1.dat".
    SELECT F2 ASSIGN TO "sfn1ex2.dat".
I-O-CONTROL.
    SAME RECORD AREA FOR F2 F1. *> <<
DATA DIVISION.
FILE SECTION.
FD F1.
01 F1-REC PIC X(6).
FD F2 IS EXTERNAL.
01 F2-REC PIC X(6).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
END PROGRAM SFN1EX.
