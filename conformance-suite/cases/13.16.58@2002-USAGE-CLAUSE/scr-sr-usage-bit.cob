*>--- conformance-case
*> id: scr-sr-usage-bit
*> rules: [2002-SR-13.16.58.2-16, 2014-SR-13.18.60.2-17, SR-13.18.60.3-17]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-usage-bit-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.58.2 SR16: "In a screen description entry, only DISPLAY or NATIONAL may be specified." A refusal: an
*> elementary screen item has USAGE BIT; its PICTURE is that of a boolean item, which the usage asks for. Nothing
*> else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.60.2 SR17, §2023:13.18.60.3 SR17.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX048.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(3) VALUE 1.
01  WS-B PIC 1(3) VALUE B"101".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 1(3) FROM WS-B USAGE BIT. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
