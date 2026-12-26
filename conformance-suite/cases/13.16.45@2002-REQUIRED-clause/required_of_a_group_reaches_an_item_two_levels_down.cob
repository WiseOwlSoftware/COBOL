*>--- conformance-case
*> id: required_of_a_group_reaches_an_item_two_levels_down
*> rules: [2002-GR-13.16.45.2-7, 2014-GR-13.18.47.2-7, GR-13.18.47.3-7]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: required_of_a_group_reaches_an_item_two_levels_down.in
*> source-format: free
*>---
*> §2023:13.18.47.3 GR7 (§2014:13.18.47.2 GR7, §2002:13.16.45.2 GR7): "If a REQUIRED clause is specified in a group screen
*> item, it applies to each elementary input screen item in that group." G1 has the clause. F1 is in G2, a group within G1
*> that has none. An alphanumeric item satisfies the clause when it "contains at least one non-space character" (GR3), so
*> the ACCEPT of F1 rejects the enter key while F1 is empty and ends after Y and the enter key. F2, which is not in G1,
*> then gets DEF.
*> A compiler that takes the clause only from the group directly above the item ends the first ACCEPT with an empty F1,
*> and the second one gets Y. The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. REQNEST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  WS-B PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  G1 REQUIRED.
        10  G2.
            15  F1 LINE 1 COLUMN 1 PIC X(3) USING WS-A.
    05  F2 LINE 2 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT F1 END-ACCEPT
    ACCEPT F2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "GROUP WITHIN THE GROUP=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT ACCEPT=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
