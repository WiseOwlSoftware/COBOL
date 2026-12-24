*>--- conformance-case
*> id: 2002-SR-14_8_1_2-5-3
*> rules: [2002-SR-14.8.1.2-5, 2014-SR-14.9.1.2-5, SR-14.9.1.3-5]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.1.2 SR5: "Identifier-3 and identifier-4 shall be unsigned integer data items." A refusal: the item of the
*> LINE phrase of the ACCEPT is unsigned and not an integer. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:14.9.1.2 SR5, §2023:14.9.1.3 SR5.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRACCD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9V9 VALUE 1.
01  WS-A PIC X(3) VALUE SPACES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT SCR AT LINE WS-N
    DISPLAY "ACCEPTED"
    STOP RUN.
