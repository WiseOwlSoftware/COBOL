*>--- conformance-case
*> id: 2002-GR-14_8_1-p2
*> rules: [2002-GR-14.8.1-p2, 2014-GR-14.9.1-p3, GR-14.9.1.1-p3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-14_8_1-p2.in
*> source-format: free
*>---
*> §2002:14.8.1 p2: "The execution of an ACCEPT screen statement causes the following sequence of events": initial
*> values are moved to the input fields, the screen is displayed, "The cursor is positioned to the specified or default
*> input field", the operator may modify the input items, "The contents of the screen items that are consistent with
*> their descriptions are moved to the specified destination fields", "The line and column of the cursor when input
*> terminates are placed into the data item referenced in the CURSOR clause, if any" and "Appropriate statements in the
*> ON EXCEPTION or NOT ON EXCEPTION clauses, if any, are executed." The operator keys 4 characters in the first item,
*> where the cursor starts by default, since 000000 is no position of an item, and the enter key. The first field gets
*> them, the second its unchanged initial value, and the phrase sees the new field and the new cursor position. A
*> compiler that leaves out a step, or executes the phrase before the transfer, shows it.
*> In the second ACCEPT the item of the CURSOR clause holds 003001, the start of the second input field, so the key Z
*> goes there; a compiler that starts at the first field in every case puts it into that one. In the third the one
*> input item is on line 0 and takes no part (§2002:13.16.33.3 GR14): the ACCEPT is unsuccessful, and of the two
*> phrases ON EXCEPTION is the appropriate one (§2002:14.8.1.3 GR25). The display and the reaction to inconsistent data
*> are not shown. The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:14.9.1 p3, §2023:14.9.1.1 p3.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACCSEQ.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 0.
01  WS-CUR-X REDEFINES WS-CUR PIC X(6).
01  WS-A PIC X(5) VALUE "I".
01  WS-F PIC X(5) VALUE "SECND".
01  WS-B PIC X(5) VALUE "?????".
01  SAVED-FIELD PIC X(5) VALUE "?????".
01  SAVED-CURSOR PIC X(6) VALUE "??????".
01  WS-C PIC X(3) VALUE SPACES.
01  WS-D PIC X(3) VALUE SPACES.
01  WS-Z PIC 9 VALUE 0.
01  R3 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 1 PIC X(5) USING WS-A.
    05  LINE 3 COLUMN 1 PIC X(5) FROM WS-F TO WS-B.
01  S2.
    05  LINE 2 COLUMN 1 PIC X(3) USING WS-C.
    05  LINE 3 COLUMN 1 PIC X(3) USING WS-D.
01  S3.
    05  LINE WS-Z COLUMN 1 PIC X(3) USING WS-D.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION CONTINUE
        NOT ON EXCEPTION
            MOVE WS-A TO SAVED-FIELD
            MOVE WS-CUR-X TO SAVED-CURSOR
    END-ACCEPT
    MOVE 003001 TO WS-CUR
    ACCEPT S2 END-ACCEPT
    ACCEPT S3
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "MODIFIED=" WS-A (1:4) DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "INITIAL VALUE=" WS-B DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD IN THE PHRASE=" SAVED-FIELD (1:4) DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CURSOR IN THE PHRASE=" SAVED-CURSOR DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CURSOR AT THE SECOND ITEM=" WS-C "/" WS-D "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO INPUT ITEM, THE PHRASE EXECUTED " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
