*>--- conformance-case
*> id: scr-sr-foreground-color-is-a-function
*> rules: [2002-SR-13.16.21.2-1, 2014-SR-13.18.23.2-1, SR-13.18.23.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-foreground-color-is-a-function-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.21.2 SR1: "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage
*> section as an unsigned integer data item." A refusal: the FOREGROUND-COLOR clause has FUNCTION ABS of -3. The
*> function references a temporary data item (§2002:8.4.2.2.3 GR1), which none of the four sections describes, so the
*> integer form of ABS, which may stand in the LINE phrase of a DISPLAY statement, may not stand here. Nothing else in
*> the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.23.2 SR1, §2023:13.18.23.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRXFNC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9 VALUE 3.
01  R1 PIC X(4) VALUE "NONE".
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 FOREGROUND-COLOR FUNCTION ABS (-3) VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY RESULT-GAP
    DISPLAY R1
    STOP RUN.
