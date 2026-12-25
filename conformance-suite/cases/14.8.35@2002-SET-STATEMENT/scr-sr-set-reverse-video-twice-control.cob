*>--- conformance-case
*> id: scr-sr-set-reverse-video-twice-control
*> rules: [2002-SR-14.8.35.2-15, 2014-SR-14.9.35.2-15, SR-14.9.39.3-15]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-set-reverse-video-twice: the same program without the violation; the second attribute of the
*> statement is BLINK.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC069.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  SCR-F LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    SET SCR-F ATTRIBUTE REVERSE-VIDEO ON BLINK OFF
    DISPLAY "OK"
    STOP RUN.
