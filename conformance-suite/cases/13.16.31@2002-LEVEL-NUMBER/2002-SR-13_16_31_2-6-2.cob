*>--- conformance-case
*> id: 2002-SR-13_16_31_2-6-2
*> rules: [2002-SR-13.16.31.2-6, 2014-SR-13.18.33.2-6, SR-13.18.33.3-6]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.31.2 SR6: "Screen description entries shall have level-numbers 1 through 49." A refusal: an
*> elementary screen entry has level-number 50, and no group between it and level 01 breaks the limit of a group
*> (§2002:13.15.2 SR3). A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.33.2 SR6, §2023:13.18.33.3 SR6.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRLVL50.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
SCREEN SECTION.
01  SCR.
    50  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
