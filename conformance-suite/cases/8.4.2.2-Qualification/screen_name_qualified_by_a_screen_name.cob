*>--- conformance-case
*> id: screen_name_qualified_by_a_screen_name
*> rules: [FMT-8.4.2.2.2, 2002-FMT-8.4.1.1.1, 2014-FMT-8.4.1.1.1, GR-8.3.2.2-p2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: screen_name_qualified_by_a_screen_name.in
*> source-format: free
*>---
*> §2023:8.4.2.2.2, §2014:8.4.1.1.1, §2002:8.4.1.1.1, format 5: screen-name-1 with IN or OF screen-name-2, more than once. The two
*> screens have the same names inside and the outer screen-name alone tells them apart. The operator enters TWO in the item of the
*> second screen and then ONE in the item of the first screen: each value stands in the item its own screen transfers to.
*> Fails if the qualifier is refused, or if both references are resolved to one screen: then one of the two items keeps "???".
IDENTIFICATION DIVISION.
PROGRAM-ID. S24QSN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-1 PIC X(3) VALUE "???".
01 WS-2 PIC X(3) VALUE "???".
01 RESULT-GAP PIC X(60) VALUE ALL "*".
01 RESULT-LINE PIC X(60).
SCREEN SECTION.
01 S1.
    05 PART-A.
        10 TXT LINE 2 COLUMN 1 PIC X(3) TO WS-1.
01 S2.
    05 PART-A.
        10 TXT LINE 3 COLUMN 1 PIC X(3) TO WS-2.
PROCEDURE DIVISION.
MAIN-P.
    ACCEPT TXT IN S2
    ACCEPT TXT OF PART-A OF S1
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST=" WS-1 " SECOND=" WS-2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
