*>--- conformance-case
*> id: 2002-SR-14_8_10_2-3-4
*> rules: [2002-SR-14.8.10.2-3, 2014-SR-14.9.10.2-3, SR-14.9.11.3-3]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.10.2 SR3: "Identifier-2 and identifier-3 shall be unsigned integer data items." A refusal: the item of the
*> LINE phrase of the DISPLAY is alphanumeric; its content is digits. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:14.9.10.2 SR3, §2023:14.9.11.3 SR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRDISX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC XX VALUE "01".
01  WS-A PIC X(3) VALUE SPACES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY SCR AT LINE WS-N
    DISPLAY "ACCEPTED"
    STOP RUN.
