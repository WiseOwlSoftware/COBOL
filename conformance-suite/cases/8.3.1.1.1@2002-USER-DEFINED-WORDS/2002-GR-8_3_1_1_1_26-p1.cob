*>--- conformance-case
*> id: 2002-GR-8_3_1_1_1_26-p1
*> rules: [2002-GR-8.3.1.1.1.26-p1, 2014-GR-8.3.1.1.1.26-p1, GR-8.3.2.2.27-p1,
*>    GR-8.3.2.2.6-p1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-8_3_1_1_1_26-p1.in
*> source-format: free
*>---
*> §2002:8.3.1.1.1.26 p1: "A screen-name identifies a screen description entry in the screen section." Three ACCEPT
*> statements name three entries of one record: the second item, the first item and the record. The keys of each go
*> to the items of the entry it names: CCC and the enter key to the second item; DDD to the first, whose AUTO clause
*> ends its ACCEPT; EEE and FFF to the two items of the record. A compiler that takes the whole record for the name
*> of an item puts CCC into the first field. The standard input holds the keys of the operator; a line end is the
*> enter key.
*> The later texts have the same rule: §2014:8.3.1.1.1.26 p1, §2023:8.3.2.2.27 p1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SCRNAME.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "???".
01  WS-B PIC X(3) VALUE "???".
01  WS-A1 PIC X(3) VALUE "???".
01  WS-B1 PIC X(3) VALUE "???".
01  WS-A2 PIC X(3) VALUE "???".
01  WS-B2 PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  F1 LINE 1 COLUMN 1 PIC X(3) TO WS-A AUTO.
    05  F2 LINE 2 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT F2 END-ACCEPT
    MOVE WS-A TO WS-A1
    MOVE WS-B TO WS-B1
    ACCEPT F1 END-ACCEPT
    MOVE WS-A TO WS-A2
    MOVE WS-B TO WS-B2
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND ITEM NAMED=" WS-A1 " " WS-B1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST ITEM NAMED=" WS-A2 " " WS-B2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "RECORD NAMED=" WS-A " " WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
