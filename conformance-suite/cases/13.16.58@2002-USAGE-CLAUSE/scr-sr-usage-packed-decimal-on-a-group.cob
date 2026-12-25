*>--- conformance-case
*> id: scr-sr-usage-packed-decimal-on-a-group
*> rules: [2002-SR-13.16.58.2-16, 2014-SR-13.18.60.2-17, SR-13.18.60.3-17]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-usage-packed-decimal-on-a-group-control
*> requires: [A.4.2, A.3-23]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.58.2 SR16: "In a screen description entry, only DISPLAY or NATIONAL may be specified." A refusal: the
*> group screen item SCR-G has USAGE PACKED-DECIMAL. Nothing else in the program is wrong. A compiler that accepts it
*> fails.
*> The later texts have the same rule: §2014:13.18.60.2 SR17, §2023:13.18.60.3 SR17.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX064.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(3) VALUE 7.
SCREEN SECTION.
01  SCR.
    05  SCR-G USAGE PACKED-DECIMAL. *> <<
        10  LINE 1 COLUMN 1 PIC 9(3) USING WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
