*>--- conformance-case
*> id: 2002-SR-13_16_31_2-6-3
*> rules: [2002-SR-13.16.31.2-6, 2014-SR-13.18.33.2-6, SR-13.18.33.3-6]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.31.2 SR6: "Screen description entries shall have level-numbers 1 through 49." A refusal: a screen entry
*> has level-number 77, which is for a data description entry (§2002:13.16.31.2 SR5). The
*> screen record is complete without it, so its level-number is the one fault. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.33.2 SR6, §2023:13.18.33.3 SR6.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRLVL77.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    77  LINE 2 COLUMN 1 VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
