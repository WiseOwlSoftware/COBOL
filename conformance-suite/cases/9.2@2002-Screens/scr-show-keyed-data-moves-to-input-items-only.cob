*>--- conformance-case
*> id: scr-show-keyed-data-moves-to-input-items-only
*> rules: [2002-GR-9.2.4-p5, 2014-GR-9.2.4-p5, GR-9.2.4-p5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-keyed-data-moves-to-input-items-only.in
*> source-format: free
*>---
*> §2002:9.2.4 p5: "Once the keyboard is enabled for operator input, the operator may move the cursor to elementary
*> screen items whose specification includes a TO or USING clause. Depending on the screen description entry for the
*> item, the operator may move the cursor to characters within the displayed item." The part shown is where the
*> operator's keying takes the cursor: to the items with a TO or USING clause, never to an item with FROM or VALUE
*> alone, and on to the later characters of an item. The movement by keys that change the position of the cursor is
*> not shown: those keys are the implementor's (§2002:B.1 item 37: "Cursor (the cursor movement if keys are defined
*> that change the cursor position). This item is optional.").
*> The record has, in this order, an item with TO and AUTO (line 1), an item with FROM (line 2), an item with VALUE
*> (line 3), an item with USING and AUTO (line 4) and an item of five characters with TO (line 5, column 3). The cursor
*> locator 001001 starts the cursor in the first one (§2002:14.8.1.3 GR18). The key 1 fills it, and "The AUTO clause
*> causes the cursor to be automatically moved to the next input field declared for the screen item"
*> (§2002:13.16.3.2 GR4): that is the USING item on line 4, since the two items between have neither TO nor USING. The
*> key 2 fills that one and the cursor moves to the last item, where X is keyed at column 3 and Y at column 4. The
*> enter key is pressed with the cursor at the third character of the item, line 5, column 5 (§2002:9.2.5 p2: "the
*> cursor locator is set to indicate the position of the visible cursor at the time the operator presses the
*> terminator key or a function key"). The three data items hold 1, 2 and XY.
*> Fails if a compiler lets the keying reach the FROM item or the VALUE item (the key 2 then goes to one of them, the
*> USING item gets X or keeps its space, and the last item holds less), or leaves the cursor at the first character
*> of the last item (the locator is then column 3 or 4, and the item holds Y alone or X alone).
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rules: §2014:9.2.4 p5, §2023:9.2.4 p5; §2014:A.1 item 42, §2023:A.1 item 45;
*> §2014:14.9.1.3 GR18, §2023:14.9.1.4 GR18; §2014:13.18.3.2 GR4, §2023:13.18.3.3 GR4; §2014:9.2.5 p2,
*> §2023:9.2.5 p2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWKEYMV.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR.
    05  CUR-LINE PIC 9(3) VALUE 1.
    05  CUR-COLUMN PIC 9(3) VALUE 1.
01  WS-A PIC X VALUE "?".
01  WS-O PIC X VALUE "O".
01  WS-B PIC X VALUE SPACE.
01  WS-C PIC X(5) VALUE "?????".
01  E-LINE PIC ZZ9.
01  E-COLUMN PIC ZZ9.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X TO WS-A AUTO.
    05  LINE 2 COLUMN 1 PIC X FROM WS-O.
    05  LINE 3 COLUMN 1 VALUE "V".
    05  LINE 4 COLUMN 1 PIC X USING WS-B AUTO.
    05  LINE 5 COLUMN 3 PIC X(5) TO WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "TO ITEM=" WS-A " USING ITEM=" WS-B " LAST ITEM=" WS-C "."
        DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE CUR-LINE TO E-LINE
    MOVE CUR-COLUMN TO E-COLUMN
    MOVE SPACES TO RESULT-LINE
    STRING "ENTER KEY AT LINE " E-LINE " COLUMN " E-COLUMN
        DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
