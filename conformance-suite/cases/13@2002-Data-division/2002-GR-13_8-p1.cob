*>--- conformance-case
*> id: 2002-GR-13_8-p1
*> rules: [2002-GR-13.8-p1, 2014-GR-13.9-p1, GR-13.9.1-p1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_8-p1.in
*> source-format: free
*>---
*> §2002:13.8 p1: "The screen section describes the screens to be displayed during terminal I-O. The screen section
*> describes screen records and subordinate screen items." The section has two screen records, each with an item of
*> its own at the same place. The first ACCEPT reads the item of the second record and the next one the item of the
*> first, by the group in which it is. A compiler that joins the records, or does not find a subordinate item, puts
*> the keys into another field. The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:13.9 p1, §2023:13.9.1 p1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SCRSECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "???".
01  WS-B PIC X(3) VALUE "???".
01  WS-A1 PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  G1.
        10  LINE 1 COLUMN 1 PIC X(3) TO WS-A.
01  S2.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S2 END-ACCEPT
    MOVE WS-A TO WS-A1
    ACCEPT G1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST RECORD BEFORE ITS ACCEPT=" WS-A1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND RECORD=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM OF THE FIRST RECORD=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
