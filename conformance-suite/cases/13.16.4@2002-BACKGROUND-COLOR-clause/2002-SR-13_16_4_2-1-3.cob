*>--- conformance-case
*> id: 2002-SR-13_16_4_2-1-3
*> rules: [2002-SR-13.16.4.2-1, 2014-SR-13.18.4.2-1, SR-13.18.4.3-1]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.4.2 SR1: "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage section
*> as an unsigned integer data item." A refusal: the item of the BACKGROUND-COLOR clause is unsigned and not an integer.
*> A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.4.2 SR1, §2023:13.18.4.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRBGCD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9V9 VALUE 1.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 BACKGROUND-COLOR WS-N VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
