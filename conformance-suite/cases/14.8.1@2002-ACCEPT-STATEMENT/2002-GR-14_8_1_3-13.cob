*>--- conformance-case
*> id: 2002-GR-14_8_1_3-13
*> rules: [2002-GR-14.8.1.3-13, 2014-GR-14.9.1.3-13, GR-14.9.1.4-13]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-14_8_1_3-13.in
*> source-format: free
*>---
*> §2002:14.8.1.3 GR13: "Identifiers specified in FROM or USING clauses or literals specified in FROM or VALUE
*> clauses provide the initial values displayed for the associated screen item during execution of an ACCEPT screen
*> statement." The operator presses only the enter key, so each input item is transferred with its initial value
*> (GR22): the USING item, a FROM identifier, a FROM literal, spaces for an alphanumeric item with none of the three
*> clauses and zeros for a numeric one. A compiler that starts a FROM item empty, or does not touch the field of an
*> item without an initial value, shows it. The standard input holds the keys of the operator; a line end is the
*> enter key.
*> The later texts have the same rule: §2014:14.9.1.3 GR13, §2023:14.9.1.4 GR13.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACCINIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "USE".
01  WS-F PIC X(3) VALUE "FRM".
01  WS-B PIC X(3) VALUE "???".
01  WS-C PIC X(3) VALUE "???".
01  WS-D PIC X(3) VALUE "???".
01  WS-N PIC 9(3) VALUE 777.
01  WS-NE PIC ZZ9.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
    05  LINE 2 COLUMN 1 PIC X(3) FROM WS-F TO WS-B.
    05  LINE 3 COLUMN 1 PIC X(3) FROM "LIT" TO WS-C.
    05  LINE 4 COLUMN 1 PIC X(3) TO WS-D.
    05  LINE 5 COLUMN 1 PIC 9(3) TO WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE WS-N TO WS-NE
    MOVE SPACES TO RESULT-LINE
    STRING "USING=" WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FROM IDENTIFIER=" WS-B DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FROM LITERAL=" WS-C DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC, NO CLAUSE=" WS-D "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC, NO CLAUSE=" WS-NE DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
