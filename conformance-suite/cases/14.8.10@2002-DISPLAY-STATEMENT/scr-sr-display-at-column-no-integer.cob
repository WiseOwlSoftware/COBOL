*>--- conformance-case
*> id: scr-sr-display-at-column-no-integer
*> rules: [2002-SR-14.8.10.2-3, 2014-SR-14.9.10.2-3, SR-14.9.11.3-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-display-at-column-no-integer-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:14.8.10.2 SR3: "Identifier-2 and identifier-3 shall be unsigned integer data items." A refusal: the item of
*> the COLUMN phrase of the DISPLAY is unsigned and has a decimal position, so it is no integer. Nothing else in the
*> program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:14.9.10.2 SR3, §2023:14.9.11.3 SR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX059.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9V9 VALUE 1.
01  WS-A PIC X(3) VALUE SPACES.
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY SCR AT COLUMN WS-N *> <<
    DISPLAY RESULT-GAP
    DISPLAY "ACCEPTED"
    STOP RUN.
