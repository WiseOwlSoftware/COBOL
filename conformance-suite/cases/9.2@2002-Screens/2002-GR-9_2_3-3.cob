*>--- conformance-case
*> id: 2002-GR-9_2_3-3
*> rules: [2002-GR-9.2.3-3, 2002-GR-9.2.3-L2.3, 2002-GR-14.8.1.3-25, 2014-GR-9.2.3-3, GR-9.2.3-3,
*>     2014-GR-9.2.3-L2.3, 2014-GR-14.9.1.3-25, GR-14.9.1.4-25]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: 2002-GR-9_2_3-3.in
*> source-format: free
*>---
*> §2002:9.2.3 GR3: "Unsuccessful completion. The input statement was not successfully executed. Further terminal I-O
*> statements are not precluded." §2002:9.2.3 GRL2.3a: "CRT status = 8000. The ACCEPT screen statement was
*> unsuccessful because no input screen item was located at a valid screen position." §2002:14.8.1.3 GR25a: "If the
*> ON EXCEPTION phrase is specified in the ACCEPT statement, control is transferred to imperative-statement-1." The
*> only input item is on line 0, where no item is (§2002:13.16.33.3 GR14), so the ACCEPT takes no key and executes
*> its ON EXCEPTION phrase with the status 8000. The same ACCEPT with line 1 then gets ABC. A compiler that takes
*> line 0 as line 1 gives ABC to the first ACCEPT; one that ends the terminal after the failure does not execute the
*> second. The status 8001 is not shown: whether inconsistent data may remain is the implementor's choice
*> (§2002:14.8.1.3 GR20). The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rules: §2014:9.2.3 GR3, §2023:9.2.3 GR3, §2014:9.2.3 L2.3, §2014:14.9.1.3 GR25,
*> §2023:14.9.1.4 GR25.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. CRTFAIL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-CRT-1 PIC X(4) VALUE "NONE".
01  WS-L PIC 9 VALUE 0.
01  WS-A PIC X(3) VALUE "KEP".
01  WS-A1 PIC X(3) VALUE "???".
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE WS-L COLUMN 1 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION
            MOVE "EXC" TO R1
            MOVE WS-CRT TO WS-CRT-1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    MOVE WS-A TO WS-A1
    MOVE 1 TO WS-L
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 0 " R1 " " WS-CRT-1 " " WS-A1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT ACCEPT " R2 " " WS-CRT " " WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
