*>--- conformance-case
*> id: scr-legal-display-at-line-column-items
*> rules: [2002-SR-14.8.10.2-3, 2014-SR-14.9.10.2-3, SR-14.9.11.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-legal-display-at-line-column-items.in
*> source-format: free
*>---
*> §2002:14.8.10.2 SR3: "Identifier-2 and identifier-3 shall be unsigned integer data items." The legal side: an
*> unsigned integer item in the LINE phrase and one in the COLUMN phrase of the DISPLAY statement.
*> The phrases give the start of the record (§2002:14.8.10.3 GR13: "The LINE and COLUMN phrases give the position on
*> the terminal display screen at which the screen record associated with screen-name-1 is to start."), and the
*> output item of the record is in its line 1 and its column 1. The statement is executed three times: with 1 and 1
*> the DISPLAY is successful; with 999 in the item of the LINE phrase the item is on line 999, which no terminal has
*> (§2002:13.16.33.3 GR14: "the EC-SCREEN-LINE-NUMBER exception condition is set to exist"); with 999 in the item of
*> the COLUMN phrase it starts in column 999, which no terminal has (§2002:13.16.14.3 GR19: "the
*> EC-SCREEN-STARTING-COLUMN exception condition is set to exist"). The checking of EC-SCREEN is on, so the second
*> and the third DISPLAY execute ON EXCEPTION (§2002:14.8.10.3 GR17, GR18) and FUNCTION EXCEPTION-STATUS gives the
*> name of the condition. A compiler that refuses an item in a phrase does not translate the program, and one that
*> does not read it, or reads the item of the other phrase, gives another result.
*> The later texts have the same rule: §2014:14.9.10.2 SR3, §2023:14.9.11.3 SR3.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGDAT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-L1 PIC 9(3) VALUE 1.
01  WS-C1 PIC 9(3) VALUE 1.
01  R PIC X(3) VALUE "???".
01  EC-NAME PIC X(25) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "X".
PROCEDURE DIVISION.
MAIN-PARA.
    PERFORM DISPLAY-1
    MOVE SPACES TO RESULT-LINE
    STRING "LINE ITEM 1, COLUMN ITEM 1=" DELIMITED BY SIZE R DELIMITED BY SPACE " " DELIMITED BY SIZE
        EC-NAME DELIMITED BY SPACE "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE 999 TO WS-L1
    PERFORM DISPLAY-1
    MOVE SPACES TO RESULT-LINE
    STRING "LINE ITEM 999=" DELIMITED BY SIZE R DELIMITED BY SPACE " " DELIMITED BY SIZE
        EC-NAME DELIMITED BY SPACE "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE 1 TO WS-L1
    MOVE 999 TO WS-C1
    PERFORM DISPLAY-1
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN ITEM 999=" DELIMITED BY SIZE R DELIMITED BY SPACE " " DELIMITED BY SIZE
        EC-NAME DELIMITED BY SPACE "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
DISPLAY-1.
    MOVE SPACES TO EC-NAME
    DISPLAY S1 AT LINE WS-L1 COLUMN WS-C1
        ON EXCEPTION
            MOVE "EXC" TO R
            MOVE FUNCTION EXCEPTION-STATUS TO EC-NAME
        NOT ON EXCEPTION MOVE "OK" TO R
    END-DISPLAY.
