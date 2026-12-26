*>--- conformance-case
*> id: scr-legal-accept-at-linage-counter
*> rules: [2002-GR-8.4.2.13.3-1, 2014-GR-8.4.2.14.3-1, GR-8.4.3.14.4-1, 2002-SR-14.8.1.2-5, 2014-SR-14.9.1.2-5,
*>    SR-14.9.1.3-5]
*> accept: {from: 2002}
*> requires: [A.3-37, A.4.11, A.4.2]
*> stdin: scr-legal-accept-at-linage-counter.in
*> source-format: free
*>---
*> §2002:14.8.1.2 SR5: "Identifier-3 and identifier-4 shall be unsigned integer data items." An identifier may be a
*> qualified LINAGE-COUNTER (§2002:8.4.2.1.1), and "LINAGE-COUNTER references a temporary unsigned integer data item"
*> (§2002:8.4.2.13.3 GR1).
*> The position of the input item is read from the cursor locator: the enter key ends the ACCEPT with no other key, so
*> the cursor is where the statement puts it, at the start of the input item (§2002:14.8.1.3 GR18, GR23). The first
*> three characters are the line and the last three the column (§2002:9.2.5). The item is in line 2 and column 3 of its
*> record, so a record that starts in line L and column C has it in line L + 1 and column C + 2 (§2002:14.8.1.3 GR15). A
*> phrase that is not written gives line 1 or column 1 (GR16, GR17).
*> The OPEN statement sets LINAGE-COUNTER to 1 (§2002:13.16.32.3 GR7 d): line 2, column 3 for the LINE phrase alone.
*> The WRITE statement AFTER ADVANCING 2 LINES makes it 3 (GR7 c 2): line 4, column 3 for the LINE phrase alone and
*> line 2, column 5 for the COLUMN phrase alone. A compiler that refuses it in a phrase does not translate the program.
*> The later texts have the same rules: §2014:8.4.2.14.3 GR1, §2014:14.9.1.2 SR5, §2023:8.4.3.14.4 GR1,
*> §2023:14.9.1.3 SR5.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGALC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SLGALC.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT LINAGE IS 10 LINES.
01  PRT-REC PIC X(10).
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE ZERO.
01  WS-T PIC X VALUE SPACE.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 3 PIC X TO WS-T.
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT PRT
    ACCEPT S1 AT LINE LINAGE-COUNTER END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "AFTER OPEN=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    MOVE "X" TO PRT-REC
    WRITE PRT-REC AFTER ADVANCING 2 LINES
    ACCEPT S1 AT LINE LINAGE-COUNTER OF PRT END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "AFTER 2 LINES=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S1 AT COLUMN LINAGE-COUNTER END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "AS THE COLUMN=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    CLOSE PRT
    STOP RUN.
