*>--- conformance-case
*> id: scr-fmt-foreground-color
*> rules: [2002-FMT-13.16.21.1, 2014-FMT-13.18.23.1, FMT-13.18.23.2, DOC-A.4.2-13, 2014-DOC-A.4.1-13, 2002-DOC-B.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-fmt-foreground-color.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.21.1, the general format of the FOREGROUND-COLOR clause: the word IS may be written or left out, and
*> the operand is integer-1 or identifier-1. The first item writes IS and an identifier, the second neither IS nor
*> an identifier. Both items hold spaces and are accepted: the keys AB fill the first, whose AUTO clause moves the
*> cursor to the second (§2002:13.16.3.2 GR4), which takes C before the enter key. A compiler that lacks a form
*> does not translate the program, and one that drops an entry with the clause leaves its data item as it was.
*> The later texts have the same format: §2014:13.18.23.1, §2023:13.18.23.2.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFMFGC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-COLOR PIC 9 VALUE 6.
01  WS-A PIC X(2) VALUE SPACES.
01  WS-B PIC X(2) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1 AUTO.
    05  LINE 1 COLUMN 1 PIC X(2) USING WS-A FOREGROUND-COLOR IS WS-COLOR.
    05  LINE 2 COLUMN 1 PIC X(2) USING WS-B FOREGROUND-COLOR 2.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "IDENTIFIER WITH IS=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "INTEGER WITHOUT IS=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
