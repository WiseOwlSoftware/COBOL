*>--- conformance-case
*> id: scr-sr-using-a-screen-item
*> rules: [2002-SR-13.16.59.2-3, 2014-SR-13.18.61.2-3, SR-13.18.61.3-3]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.59.2 SR3: "Identifier-1 shall be defined in the file, working-storage, local-storage, or linkage
*> section." A refusal: the USING clause names a screen item, which is in none of the four sections. Nothing else in
*> the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.61.2 SR3, §2023:13.18.61.3 SR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX037.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  SCR-A LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
    05  LINE 2 COLUMN 1 PIC X(3) USING SCR-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
