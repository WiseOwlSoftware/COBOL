*>--- conformance-case
*> id: scr-sr-accept-at-column-signed
*> rules: [2002-SR-14.8.1.2-5, 2014-SR-14.9.1.2-5, SR-14.9.1.3-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-accept-at-column-signed-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.1.2 SR5: "Identifier-3 and identifier-4 shall be unsigned integer data items." A refusal: the item of
*> the COLUMN phrase of the ACCEPT, identifier-4, is a signed integer. Nothing else in the program is wrong. A
*> compiler that accepts it fails.
*> The later texts have the same rule: §2014:14.9.1.2 SR5, §2023:14.9.1.3 SR5.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX057.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC S99 VALUE 1.
01  WS-A PIC X(3) VALUE SPACES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT SCR AT COLUMN WS-N *> <<
    DISPLAY "ACCEPTED"
    STOP RUN.
