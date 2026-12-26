*>--- conformance-case
*> id: scr-sr-set-highlight-and-lowlight-with-one-setting-control
*> rules: [2002-SR-14.8.35.2-16, 2014-SR-14.9.35.2-16, SR-14.9.39.3-16]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-set-highlight-and-lowlight-with-one-setting: the same program without the violation;
*> LOWLIGHT is replaced by BLINK.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC072.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  SCR-F LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    SET SCR-F ATTRIBUTE HIGHLIGHT BLINK ON
    DISPLAY "OK"
    STOP RUN.
