*>--- conformance-case
*> id: scr-sr-accept-group-beside-an-input-item
*> rules: [2002-SR-14.8.1.2-4, 2014-SR-14.9.1.2-4, SR-14.9.1.3-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-accept-group-beside-an-input-item-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:14.8.1.2 SR4: "Screen-name-1 may reference a group item containing screen items with FROM or VALUE clauses
*> only if the group also contains screen items with TO or USING clauses." A refusal: the ACCEPT names the group G1,
*> whose items have a VALUE and a FROM clause. The one item with a TO clause is in the same record and outside the
*> group. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:14.9.1.2 SR4, §2023:14.9.1.3 SR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX065.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  WS-B PIC X(3) VALUE "XYZ".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  SCR.
    05  G1.
        10  LINE 1 COLUMN 1 VALUE "NAME".
        10  LINE 2 COLUMN 1 PIC X(3) FROM WS-B.
    05  LINE 3 COLUMN 1 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT G1 *> <<
    MOVE SPACES TO RESULT-LINE
    STRING "A=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
