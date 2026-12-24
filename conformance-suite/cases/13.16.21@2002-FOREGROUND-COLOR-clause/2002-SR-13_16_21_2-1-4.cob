*>--- conformance-case
*> id: 2002-SR-13_16_21_2-1-4
*> rules: [2002-SR-13.16.21.2-1, 2014-SR-13.18.23.2-1, SR-13.18.23.3-1]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.21.2 SR1: "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage
*> section as an unsigned integer data item." A refusal: the item of the FOREGROUND-COLOR clause is alphanumeric; its
*> content is digits. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.23.2 SR1, §2023:13.18.23.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRFGCX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC XX VALUE "01".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 FOREGROUND-COLOR WS-N VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
