*>--- conformance-case
*> id: pb390-move-corr-reference-modified-control
*> rules: [SR-14.9.25.3-12, 2014-SR-14.9.24.2-12, 2002-SR-14.8.24.2-10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb390-move-corr-reference-modified:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB390CORRRMC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 A PIC X(3) VALUE "ABC".
   05 B PIC X(3) VALUE "DEF".
01 G2.
   05 A PIC X(3) VALUE SPACES.
   05 B PIC X(3) VALUE SPACES.
PROCEDURE DIVISION.
MAIN.
    MOVE CORRESPONDING G1 TO G2.
    STOP RUN.
