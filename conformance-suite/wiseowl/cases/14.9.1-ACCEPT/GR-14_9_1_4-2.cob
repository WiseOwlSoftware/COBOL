*>--- conformance-case
*> id: GR-14_9_1_4-2
*> rules: [GR-14.9.1.4-2]
*> accept: {from: 2023}
*> stdin: GR-14_9_1_4-2.txt
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.1.4 GR2: "The implementor shall define, for each device, the size of a data transfer". WiseOwl COBOL's
*> definition for the standard input (docs/CONFORMANCE.md DOC-A.1-5): 80 characters, a shorter line filled with spaces. So
*> the first line is one whole transfer, and an item of 82 characters asks for a second one, whose characters begin at
*> position 81. The row is ruled implementor-only (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACCSIZE23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(82).
PROCEDURE DIVISION.
MAIN-P.
    ACCEPT A
    DISPLAY "FIRST " A(1:6) "]"
    DISPLAY "SECOND " A(81:2) "]"
    STOP RUN.
