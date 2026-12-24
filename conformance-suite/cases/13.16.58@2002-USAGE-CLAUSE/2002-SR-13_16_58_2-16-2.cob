*>--- conformance-case
*> id: 2002-SR-13_16_58_2-16-2
*> rules: [2002-SR-13.16.58.2-16, 2014-SR-13.18.60.2-17, SR-13.18.60.3-17]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.58.2 SR16: "In a screen description entry, only DISPLAY or NATIONAL may be specified." A refusal: the
*> screen entry has USAGE BINARY. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.60.2 SR17, §2023:13.18.60.3 SR17.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRUSAGE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(3) VALUE 1.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(3) USAGE BINARY
        FROM WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
