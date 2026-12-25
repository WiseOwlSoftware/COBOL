*>--- conformance-case
*> id: scr-sr-column-identifier-is-a-screen-item
*> rules: [2002-SR-13.16.14.2-12, 2014-SR-13.18.14.2-12, SR-13.18.14.3-12]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.14.2 SR12: "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage
*> section as an elementary unsigned integer data item." A refusal: the identifier of the COLUMN clause is an
*> elementary unsigned integer described in the screen section, the screen item SCR-N. Nothing else in the program is
*> wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.14.2 SR12, §2023:13.18.14.3 SR12.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX102.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(2) VALUE 5.
SCREEN SECTION.
01  SCR.
    05  SCR-N LINE 1 COLUMN 1 PIC 9(2) FROM WS-N.
    05  LINE 2 COLUMN SCR-N VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
