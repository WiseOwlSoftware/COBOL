*>--- conformance-case
*> id: scr-sr-line-identifier-is-a-function
*> rules: [2002-SR-13.16.33.2-12, 2014-SR-13.18.35.2-12, SR-13.18.35.3-12]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-line-identifier-is-a-function-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.33.2 SR12: "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage
*> section as an elementary unsigned integer data item." A refusal: the LINE clause has FUNCTION ABS of -3. The
*> function references a temporary data item (§2002:8.4.2.2.3 GR1), which none of the four sections describes, so the
*> integer form of ABS, which may stand in the LINE phrase of a DISPLAY statement, may not stand here. Nothing else in
*> the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.35.2 SR12, §2023:13.18.35.3 SR12.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRXFNL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9 VALUE 3.
01  R1 PIC X(4) VALUE "NONE".
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE FUNCTION ABS (-3) COLUMN 1 VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY RESULT-GAP
    DISPLAY R1
    STOP RUN.
