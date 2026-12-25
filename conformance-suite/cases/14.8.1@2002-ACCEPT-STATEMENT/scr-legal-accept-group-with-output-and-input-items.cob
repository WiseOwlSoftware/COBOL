*>--- conformance-case
*> id: scr-legal-accept-group-with-output-and-input-items
*> rules: [2002-SR-14.8.1.2-4, 2014-SR-14.9.1.2-4, SR-14.9.1.3-4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-accept-group-with-output-and-input-items.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.1.2 SR4: "Screen-name-1 may reference a group item containing screen items with FROM or VALUE clauses
*> only if the group also contains screen items with TO or USING clauses." The legal side: four ACCEPT statements
*> name a group that holds an item with FROM and one with TO (the record S1), an item with FROM and one with USING
*> (the group G2 of S2), an item with VALUE and one with TO (the group G3 of S2), and an item with VALUE and one with
*> USING (the record S4).
*> The input items hold spaces (§2002:14.8.1.3 GR13 for the items with TO alone): each ACCEPT takes one key and the
*> enter key, and the key goes to the data item of the TO or USING clause (§2002:14.8.1.3 GR22). A compiler that
*> allows no output item in the group of an ACCEPT does not translate the program, and one that leaves a statement
*> out leaves its question marks or spaces.
*> The later texts have the same rule: §2014:14.9.1.2 SR4, §2023:14.9.1.3 SR4.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGAGR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-SRC PIC X(3) VALUE "SRC".
01  WS-T1 PIC X(2) VALUE "??".
01  WS-U2 PIC X(2) VALUE SPACES.
01  WS-T3 PIC X(2) VALUE "??".
01  WS-U4 PIC X(2) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-SRC.
    05  LINE 2 COLUMN 1 PIC X(2) TO WS-T1.
01  S2.
    05  G2.
        10  LINE 1 COLUMN 1 PIC X(3) FROM WS-SRC.
        10  LINE 2 COLUMN 1 PIC X(2) USING WS-U2.
    05  G3.
        10  LINE 3 COLUMN 1 VALUE "LIT".
        10  LINE 4 COLUMN 1 PIC X(2) TO WS-T3.
01  S4.
    05  LINE 1 COLUMN 1 VALUE "LIT".
    05  LINE 2 COLUMN 1 PIC X(2) USING WS-U4.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    ACCEPT G2 END-ACCEPT
    ACCEPT G3 END-ACCEPT
    ACCEPT S4 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "RECORD WITH FROM AND TO=" WS-T1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "GROUP WITH FROM AND USING=" WS-U2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "GROUP WITH VALUE AND TO=" WS-T3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "RECORD WITH VALUE AND USING=" WS-U4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
