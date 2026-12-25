*>--- conformance-case
*> id: scr-show-from-is-the-source-to-the-destination
*> rules: [GR-13.18.25.1-p1, GR-13.18.56.1-p1]
*> accept: {from: 2023}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-show-from-is-the-source-to-the-destination.in
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.25.1 p1: "The FROM clause specifies the source of data for an ACCEPT screen statement and a DISPLAY
*> screen statement." §2023:13.18.56.1 p1: "The TO clause identifies the destination of the data in an ACCEPT screen
*> statement."
*> The ACCEPT statement: the record S1 has an item with FROM a data item and one with FROM a literal, each with TO an
*> item of its own. The ACCEPT is ended by the enter key with no other key, so each screen item has the value of its
*> source (§2023:14.9.1.4 GR13) and gives it to its destination (§2023:14.9.1.4 GR22): WS-T holds SRC and WS-U holds
*> LIT. A compiler that takes no source in an ACCEPT gives spaces, and one that mixes the destinations gives the two
*> values the other way round.
*> The DISPLAY statement: the item of S2 is numeric and its FROM item holds 12 at the first DISPLAY and XX at the
*> second. §2023:14.9.11.4 GR13: "The DISPLAY statement causes the transfer of data in accordance with the MOVE
*> statement rules to each elementary screen item that is subordinate to screen-name-1 and is specified with the FROM,
*> USING, or VALUE clause". The checking of EC-DATA-INCOMPATIBLE is on, so the reference to the numeric sending item
*> that is not numeric sets that condition (§2023:14.6.13.2 GR2) and the declarative writes the last two result lines
*> and ends the run unit. A compiler whose DISPLAY does not read the FROM item writes THE FROM ITEM WAS NOT READ
*> instead.
*> The standard input holds the keys of the operator; a line end is the enter key.
>>TURN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWFROMT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-X PIC X(2) VALUE "12".
01  WS-N REDEFINES WS-X PIC 9(2).
01  WS-F PIC X(3) VALUE "SRC".
01  WS-T PIC X(3) VALUE "???".
01  WS-U PIC X(3) VALUE "???".
01  R1 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-F TO WS-T.
    05  LINE 2 COLUMN 1 PIC X(3) FROM "LIT" TO WS-U.
01  S2.
    05  LINE 1 COLUMN 1 PIC 9(2) FROM WS-N.
PROCEDURE DIVISION.
DECLARATIVES.
D-SECT SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
D-PARA.
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY FROM A VALID ITEM " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY FROM AN INVALID ITEM " FUNCTION EXCEPTION-STATUS DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
END DECLARATIVES.
MAIN-SECT SECTION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT FROM AN ITEM, TO=" WS-T "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT FROM A LITERAL, TO=" WS-U "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY S2 END-DISPLAY
    MOVE "OK" TO R1
    MOVE "XX" TO WS-X
    DISPLAY S2 END-DISPLAY
    DISPLAY RESULT-GAP
    DISPLAY "THE FROM ITEM WAS NOT READ"
    STOP RUN.
