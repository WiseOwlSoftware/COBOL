*>--- conformance-case
*> id: 2002-GR-13_16_23_3-1-2
*> rules: [2002-GR-13.16.23.3-1, 2014-GR-13.18.25.3-1, GR-13.18.25.4-1, 2002-SR-14.8.1.2-4, 2014-SR-14.9.1.2-4,
*>    SR-14.9.1.3-4]
*> flag: {kind: syntax, at: {from: 2002}, why: "the clauses of the items of the group are in the text"}
*> control: 2002-GR-13_16_23_3-1-2-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:14.8.1.2 SR4: "Screen-name-1 may reference a group item containing screen items with FROM or VALUE clauses
*> only if the group also contains screen items with TO or USING clauses." A refusal: the ACCEPT names a group whose
*> only screen item has a FROM clause, and the group holds no item with a TO or USING clause. The rule of the FROM
*> clause makes that item an output screen item and no input one (§2002:13.16.23.3 GR1: "The subject of the entry is
*> an output screen item."). Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:14.9.1.2 SR4, §2023:14.9.1.3 SR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX064.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT SCR *> <<
    MOVE SPACES TO RESULT-LINE
    STRING "A=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
