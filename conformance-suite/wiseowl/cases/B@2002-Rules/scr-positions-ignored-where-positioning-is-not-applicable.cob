*>--- conformance-case
*> id: scr-positions-ignored-where-positioning-is-not-applicable
*> rules: [2002-GR-B.3-7, 2014-GR-A.3-18, GR-A.3-24]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:B.3 GR7, §2014:A.3 GR18, §2023:A.3 GR24: "If positioning is not applicable on the hardware device, the
*> operating system will ignore the positioning specified or implied by the DISPLAY statement." Standard output that
*> goes to a pipe or a file has no positions, and the DISPLAY of S1 at line 5, column 10 is successful there: the
*> position raises no exception. That nothing is written for the position, this comparison does not see: the unit
*> test ScreenProgramTerminalTests.OnAPipe_ThePositionsOfAScreenDisplayAreIgnored reads the whole output.
*> A compiler that refuses the position on such a device takes the ON EXCEPTION phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. SCRNOPOS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 RESULT-GAP PIC X(60) VALUE ALL "*".
01 W-RESULT PIC X(9) VALUE "NEITHER".
SCREEN SECTION.
01 S1.
   05 LINE 2 COLUMN 8 VALUE "TEXT".
PROCEDURE DIVISION.
P1.
    DISPLAY S1 AT LINE 5 COLUMN 10
        ON EXCEPTION MOVE "EXCEPTION" TO W-RESULT
        NOT ON EXCEPTION MOVE "SHOWN" TO W-RESULT
    END-DISPLAY.
    DISPLAY RESULT-GAP
    DISPLAY W-RESULT.
    STOP RUN.
