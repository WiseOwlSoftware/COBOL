*>--- conformance-case
*> id: scr-dump-inconsistent-data-8001
*> rules: [GR-9.2.3-3, GR-14.9.1.4-20, GR-14.9.1.4-21, GR-14.9.1.4-25, DOC-A.1-4, 2014-GR-14.9.1.3-20,
*>     2014-GR-14.9.1.3-21, 2014-DOC-A.1-4, 2002-GR-14.8.1.3-20, 2002-GR-14.8.1.3-21, 2002-DOC-B.1-4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-inconsistent-data-8001.in
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.1.4 GR20: "If the screen item is numeric, the entered data shall be acceptable as an argument to the
*> NUMVAL function", and when the data is verified and what inconsistent data does is the implementor's (§2023:A.1
*> item 4). WiseOwl COBOL's determination (rows I2 and I3 of docs/rearchitecture/DESIGN-screen-facility.md section
*> 2.14): a key that would leave or end with inconsistent data is refused, and when the input ends with such data in
*> a field the data remains. GR21: then "the EC-DATA-INCOMPATIBLE exception condition is set to exist. If consistent
*> data was entered into one or more screen fields, these fields are transferred as specified in General rule 22,
*> but the fields with inconsistent data are not transferred." §2023:9.2.3: CRT status 8001, "inconsistent data was
*> entered into a screen item and allowed to remain there". The operator keys OK, the tab key, two periods over the
*> zeros of the numeric field (..0 is no argument of NUMVAL) and the enter key, which is refused; the input ends
*> there. WS-A receives OK, WS-N keeps 555, and ON EXCEPTION runs (GR25). Checking for EC-DATA-INCOMPATIBLE is not
*> enabled, so no condition is raised.
*> A runtime that takes the enter key transfers a number or stops; one that reports 9001, or transfers nothing,
*> prints another line.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDBADNUM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-A PIC X(2) VALUE "??".
01  WS-N PIC 9(3) VALUE 555.
01  WS-W PIC X(3) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(2) TO WS-A.
    05  LINE 2 COLUMN 1 PIC 9(3) TO WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO WS-W
        NOT ON EXCEPTION MOVE "NOT" TO WS-W
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "CRT=" WS-CRT " " WS-W " A=" WS-A " N=" WS-N DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
