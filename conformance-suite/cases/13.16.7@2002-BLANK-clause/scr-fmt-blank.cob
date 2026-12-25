*>--- conformance-case
*> id: scr-fmt-blank
*> rules: [2002-FMT-13.16.7.1, 2014-FMT-13.18.7.1, FMT-13.18.7.2, DOC-A.4.2-5, 2014-DOC-A.4.1-5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-fmt-blank.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.7.1, the general format of the BLANK clause: BLANK LINE or BLANK SCREEN. The first item writes
*> SCREEN, the second LINE. The screen is displayed, which is when the clause acts, and then accepted: the data
*> items hold spaces, so the keys go to positions that hold spaces. AB fill the first item, whose AUTO clause moves
*> the cursor to the second (§2002:13.16.3.2 GR4), which takes C before the enter key. A compiler that lacks a form
*> does not translate the program, and one that drops an entry with the clause leaves its data item as it was.
*> The later texts have the same format: §2014:13.18.7.1, §2023:13.18.7.2.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFMBLK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(2) VALUE SPACES.
01  WS-B PIC X(2) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1 AUTO.
    05  LINE 1 COLUMN 1 BLANK SCREEN PIC X(2) USING WS-A.
    05  LINE 2 COLUMN 1 BLANK LINE PIC X(2) USING WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1 END-DISPLAY
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "BLANK SCREEN=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "BLANK LINE=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
