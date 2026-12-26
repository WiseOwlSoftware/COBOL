*>--- conformance-case
*> id: scr-sr-set-highlight-on-and-lowlight-off
*> rules: [2002-SR-14.8.35.2-16, 2014-SR-14.9.35.2-16, SR-14.9.39.3-16]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-set-highlight-on-and-lowlight-off-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:14.8.35.2 SR16: "HIGHLIGHT and LOWLIGHT shall not both be specified in the same SET statement." A refusal:
*> the SET statement sets HIGHLIGHT ON and LOWLIGHT OFF. Nothing else in the program is wrong. A compiler that
*> accepts it fails.
*> The later texts have the same rule: §2014:14.9.35.2 SR16, §2023:14.9.39.3 SR16.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX071.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  SCR-F LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    SET SCR-F ATTRIBUTE HIGHLIGHT ON LOWLIGHT OFF *> <<
    DISPLAY "ACCEPTED"
    STOP RUN.
