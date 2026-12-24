*>--- conformance-case
*> id: 2002-GR-13_15-p1
*> rules: [2002-GR-13.15-p1, 2014-GR-13.17-p1, GR-13.17.1-p1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_15-p1.in
*> source-format: free
*>---
*> §2002:13.15 p1: "A screen description entry specifies attributes, behavior, size, and location of a screen item so
*> that it can be referenced by an ACCEPT screen or a DISPLAY screen statement. The screen description entry allows
*> data items to be associated with the screen item so that the contents of the data item are displayed within the
*> screen item or the value keyed into a screen item by the operator is placed in the data item." The first entry has
*> two characters and the AUTO clause, so the item ends its input after AB; the second is on line 6 from column 4, so
*> the enter key after CDE is pressed at column 7. The keyed values are in the associated data items, which TO
*> associates in one entry and USING in the other. A compiler that takes another size, behavior or location shows
*> other values. The attributes are seen on the terminal only. The standard input holds the keys of the operator; a
*> line end is the enter key.
*> The later texts have the same rule: §2014:13.17 p1, §2023:13.17.1 p1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SCRENTRY.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 0.
01  WS-CUR-X REDEFINES WS-CUR PIC X(6).
01  WS-A PIC X(5) VALUE "?????".
01  WS-B PIC X(5) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 1 PIC X(2) TO WS-A AUTO.
    05  LINE 6 COLUMN 4 PIC X(5) USING WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "SIZE 2, AUTO=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "SIZE 5=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LOCATION=" WS-CUR-X DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
