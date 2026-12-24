*>--- conformance-case
*> id: 2002-SR-13_15_2-3-2
*> rules: [2002-SR-13.15.2-3, 2014-SR-13.17.2-3, SR-13.17.3-3]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.15.2 SR3: "Level-number shall be a number from 1 through 48." A refusal: a group screen item has
*> level-number 49. Its subordinate item then has to have a higher one, 50, which no screen entry may have
*> (§2002:13.16.31.2 SR6), so no program can break this rule alone. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.17.2 SR3, §2023:13.17.3 SR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRLVL50.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
SCREEN SECTION.
01  SCR.
    49  SCR-G.
        50  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
