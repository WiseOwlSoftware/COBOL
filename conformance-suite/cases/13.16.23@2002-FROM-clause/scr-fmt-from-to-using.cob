*>--- conformance-case
*> id: scr-fmt-from-to-using
*> rules: [2002-FMT-13.16.23.1, 2014-FMT-13.18.25.1, FMT-13.18.25.2, 2002-FMT-13.16.54.1, 2014-FMT-13.18.56.1,
*>     FMT-13.18.56.2, 2002-FMT-13.16.59.1, 2014-FMT-13.18.61.1, FMT-13.18.61.2, DOC-A.4.2-14, 2014-DOC-A.4.1-14,
*>     DOC-A.4.2-26, 2014-DOC-A.4.1-25]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-fmt-from-to-using.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.23.1, §2002:13.16.54.1 and §2002:13.16.59.1, the general formats of the FROM, TO and USING clauses:
*> TO identifier-1, FROM identifier-1, FROM literal-1 and USING identifier-1. The keys XYZ fill the item with TO
*> alone, whose AUTO clause moves the cursor on (§2002:13.16.3.2 GR4), and the enter key ends the statement. The
*> other items are transferred with their initial values (§2002:14.8.1.3 GR13, GR22): the content of the FROM
*> item, the FROM literal and the content of the USING item. A compiler that lacks a form does not translate the
*> program; one that reads USING as TO alone gives spaces for USE, and one that leaves out a transfer leaves the
*> question marks.
*> The later texts have the same formats: §2014:13.18.25.1, 13.18.56.1, 13.18.61.1; §2023:13.18.25.2, 13.18.56.2,
*> 13.18.61.2.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFMFTU.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-SRC PIC X(3) VALUE "SRC".
01  WS-D1 PIC X(3) VALUE "???".
01  WS-D2 PIC X(3) VALUE "???".
01  WS-D3 PIC X(3) VALUE "???".
01  WS-D4 PIC X(3) VALUE "USE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-D3 AUTO.
    05  LINE 2 COLUMN 1 PIC X(3) FROM WS-SRC TO WS-D1.
    05  LINE 3 COLUMN 1 PIC X(3) FROM "LIT" TO WS-D2.
    05  LINE 4 COLUMN 1 PIC X(3) USING WS-D4.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "TO ALONE=" WS-D3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FROM IDENTIFIER=" WS-D1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FROM LITERAL=" WS-D2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "USING=" WS-D4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
