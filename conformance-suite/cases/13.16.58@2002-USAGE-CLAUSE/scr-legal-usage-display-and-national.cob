*>--- conformance-case
*> id: scr-legal-usage-display-and-national
*> rules: [2002-SR-13.16.58.2-16, 2014-SR-13.18.60.2-17, SR-13.18.60.3-17,
*>    2002-GR-13.16.3.2-1, 2014-GR-13.18.3.2-1, GR-13.18.3.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-usage-display-and-national.in
*> source-format: free
*>---
*> §2002:13.16.58.2 SR16: "In a screen description entry, only DISPLAY or NATIONAL may be specified." The legal side:
*> the two phrases, each in an elementary entry and in a group entry. The four input items are an alphanumeric item
*> with USAGE DISPLAY, a national item with USAGE NATIONAL, an alphanumeric item of a group with USAGE IS DISPLAY and
*> a national item of a group with USAGE IS NATIONAL.
*> A screen item with TO alone holds spaces (§2002:14.8.1.3 GR13): the keys A, B and C fill the first three items,
*> whose AUTO clause moves the cursor on (§2002:13.16.3.2 GR4), D goes to the fourth, and the enter key ends the
*> statement (§2002:14.8.1.3 GR22). The national items go to national data items, which the program compares with
*> national literals. A compiler that refuses one of the phrases does not translate the program, and one that drops
*> an entry with it leaves the question marks.
*> The later texts have the same rule: §2014:13.18.60.2 SR17, §2023:13.18.60.3 SR17.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGUSG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X VALUE "?".
01  WS-B PIC N VALUE N"?".
01  WS-C PIC X VALUE "?".
01  WS-D PIC N(2) VALUE N"??".
01  R-B PIC X(5) VALUE "NONE".
01  R-D PIC X(5) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1 AUTO.
    05  LINE 1 COLUMN 1 PIC X USAGE DISPLAY TO WS-A.
    05  LINE 2 COLUMN 1 PIC N USAGE NATIONAL TO WS-B.
    05  USAGE IS DISPLAY.
        10  LINE 3 COLUMN 1 PIC X TO WS-C.
    05  USAGE IS NATIONAL.
        10  LINE 4 COLUMN 1 PIC N(2) TO WS-D.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    IF WS-B = N"B"
        MOVE "B" TO R-B
    ELSE
        MOVE "OTHER" TO R-B
    END-IF
    IF WS-D = N"D "
        MOVE "D" TO R-D
    ELSE
        MOVE "OTHER" TO R-D
    END-IF
    MOVE SPACES TO RESULT-LINE
    STRING "USAGE DISPLAY=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "USAGE NATIONAL=" R-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "USAGE IS DISPLAY OF THE GROUP=" WS-C "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "USAGE IS NATIONAL OF THE GROUP=" R-D "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
