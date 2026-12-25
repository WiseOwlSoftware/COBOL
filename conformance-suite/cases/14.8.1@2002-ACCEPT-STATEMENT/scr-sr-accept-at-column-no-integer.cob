*>--- conformance-case
*> id: scr-sr-accept-at-column-no-integer
*> rules: [2002-SR-14.8.1.2-5, 2014-SR-14.9.1.2-5, SR-14.9.1.3-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-accept-at-column-no-integer-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:14.8.1.2 SR5: "Identifier-3 and identifier-4 shall be unsigned integer data items." A refusal: the item of
*> the COLUMN phrase of the ACCEPT is unsigned and has a decimal position, so it is no integer. Nothing else in the
*> program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:14.9.1.2 SR5, §2023:14.9.1.3 SR5.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX063.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9V9 VALUE 1.
01  WS-A PIC X(3) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT SCR AT COLUMN WS-N *> <<
    MOVE SPACES TO RESULT-LINE
    STRING "A=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
