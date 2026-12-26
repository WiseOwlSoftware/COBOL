*>--- conformance-case
*> id: scr-fmt-display-at-line-is
*> rules: [2002-FMT-14.8.10.1, 2014-FMT-14.9.10.1, FMT-14.9.11.2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-fmt-display-at-line-is-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:14.8.10.1, format 2 of the DISPLAY statement: the LINE phrase is LINE, the optional word NUMBER, and
*> identifier-2 or integer-1. The format prints no word IS there; the LINE clause of a screen description entry does
*> (§2002:13.16.33.1). A refusal: the statement writes IS after NUMBER. Nothing else in the program is wrong. A
*> compiler that takes the word fails.
*> The later texts have the same format: §2014:14.9.10.1, §2023:14.9.11.2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPLNIS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  R1 PIC X(4) VALUE "NONE".
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE " ".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        AT LINE NUMBER IS 2 *> <<
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY RESULT-GAP
    DISPLAY R1
    STOP RUN.
