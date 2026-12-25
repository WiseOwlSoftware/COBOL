*>--- conformance-case
*> id: scr-sr-to-a-screen-item
*> rules: [2002-SR-13.16.54.2-2, 2014-SR-13.18.56.2-2, SR-13.18.56.3-2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.54.2 SR2: "Identifier-1 shall be defined in the file, working-storage, local-storage, or linkage
*> section." A refusal: the TO clause names a screen item, which is in none of the four sections. Nothing else in the
*> program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.56.2 SR2, §2023:13.18.56.3 SR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX035.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  SCR-A LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
    05  LINE 2 COLUMN 1 PIC X(3) TO SCR-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
