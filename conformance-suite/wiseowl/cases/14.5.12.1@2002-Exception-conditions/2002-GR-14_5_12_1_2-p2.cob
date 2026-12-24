*>--- conformance-case
*> id: 2002-GR-14_5_12_1_2-p2
*> rules: [2002-GR-14.5.12.1.2-p2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.5.12.1.2 p2: "the implementor is not required to produce executable code". WiseOwl COBOL's determination
*> (docs/CONFORMANCE.md 2002-DOC-B.1-50): EC-BOUND-REF-MOD is detected at compile time where the positions are integer
*> literals and the item has a fixed size. Checking is not enabled here, so the program with C (1:10) of an item of 5
*> characters is refused, COBOL2670. The row is ruled implementor-only (conformance-suite/implementor-only.json); this
*> test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. REFMODLT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C PIC X(5) VALUE "ABCDE".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY C (1:10)
    STOP RUN.
