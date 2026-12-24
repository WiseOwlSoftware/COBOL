*>--- conformance-case
*> id: 2002-SR-13_16_23_2-1-2
*> rules: [2002-SR-13.16.23.2-1, 2014-SR-13.18.25.2-1, SR-13.18.25.3-1]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.23.2 SR1: "Identifier-1 shall be defined in the file, working-storage, local-storage, or linkage
*> section." A refusal: the FROM clause names a screen item, which is in none of the four sections. A compiler that
*> accepts it fails.
*> The later texts have the same rule: §2014:13.18.25.2 SR1, §2023:13.18.25.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRFROMSC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
SCREEN SECTION.
01  SCR.
    05  SCR-A LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
    05  LINE 2 COLUMN 1 PIC X(3) FROM SCR-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
