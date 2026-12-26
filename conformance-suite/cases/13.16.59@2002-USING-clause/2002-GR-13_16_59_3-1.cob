*>--- conformance-case
*> id: 2002-GR-13_16_59_3-1
*> rules: [2002-GR-13.16.59.3-1, 2002-GR-13.16.59.3-2, 2014-GR-13.18.61.3-1, GR-13.18.61.4-1, 2014-GR-13.18.61.3-2,
*>    GR-13.18.61.4-2]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: 2002-GR-13_16_59_3-1.in
*> source-format: free
*>---
*> §2002:13.16.59.3 GR1: "Specifying the USING clause is equivalent to specifying both the TO and FROM clauses, each
*> specifying the same identifier." §2002:13.16.59.3 GR2: "The subject of the entry is both an input screen item and an
*> output screen item." As FROM: the DISPLAY references the USING item, and an item that overlaps it makes the DISPLAY
*> unsuccessful (§2002:14.8.10.3 GR12 and GR18). As TO: the USING item is the only input item of the ACCEPT, and on
*> line 0 it takes no part (§2002:13.16.33.3 GR14). §2002:9.2.3 L2.3: "CRT status = 8000. The ACCEPT screen statement
*> was unsuccessful because no input screen item was located at a valid screen position." A compiler that takes the
*> item as input only prints OUTPUT, OVERLAPPED OK; one that takes it as output only refuses the ACCEPT.
*> The initial value, as with FROM (§2002:14.8.1.3 GR13): an item of two characters has USING WS-V, which holds VWX.
*> The operator presses the enter key alone, so the item is transferred as it started, with VW, and WS-V holds VW and a
*> space. A compiler that starts the item empty leaves spaces, and one that transfers nothing leaves VWX. The keyed
*> value, as with TO (§2002:14.8.1.3 GR22): the keys KEY go to an item with USING WS-K, which held spaces, and WS-K
*> holds KEY. The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:13.18.61.3 GR1, §2023:13.18.61.4 GR1, §2014:13.18.61.3 GR2,
*> §2023:13.18.61.4 GR2.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. USINGIO.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-IN PIC X(3) VALUE "KEP".
01  WS-Z PIC 9 VALUE 0.
01  WS-CRT-1 PIC X(4) VALUE "????".
01  WS-V PIC X(3) VALUE "VWX".
01  WS-K PIC X(3) VALUE SPACES.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-IN.
    05  LINE 1 COLUMN 3 VALUE " ".
01  S2.
    05  LINE WS-Z COLUMN 1 PIC X(3) USING WS-IN.
01  S3.
    05  LINE 1 COLUMN 1 PIC X(2) USING WS-V.
01  S4.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-K.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    ACCEPT S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-ACCEPT
    MOVE WS-CRT TO WS-CRT-1
    ACCEPT S3 END-ACCEPT
    ACCEPT S4 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "OUTPUT, OVERLAPPED " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "INPUT, LINE 0 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CRT " WS-CRT-1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD " WS-IN DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "INITIAL VALUE, TWO CHARACTERS OF THREE=" WS-V "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED VALUE=" WS-K "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
