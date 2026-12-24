*>--- conformance-case
*> id: 2002-GR-14_8_1_3-18
*> rules: [2002-GR-14.8.1.3-18, 2002-GR-9.2.5-p1, 2002-GR-9.2.4-p3, 2014-GR-14.9.1.3-18, GR-14.9.1.4-18,
*>     2014-GR-9.2.5-p1, GR-9.2.5-p1, 2014-GR-9.2.4-p3, GR-9.2.4-p3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-14_8_1_3-18.in
*> source-format: free
*>---
*> §2002:14.8.1.3 GR18b: "If the CURSOR clause is specified, the initial cursor position is that represented by the
*> value of the cursor locator at the beginning of the execution of the ACCEPT screen statement. If the cursor
*> locator does not indicate a position within an input field, the cursor shall be positioned as if the CURSOR clause
*> had not been specified." §2002:9.2.5 p1: the locator indicates "the position of the visible cursor on the display
*> screen when the keyboard becomes synchronously enabled during execution of an ACCEPT screen statement."
*> §2002:9.2.4 p3: the cursor "shall indicate the position on the screen at which keyboard input will be displayed."
*> The second input item is on line 3 from column 5. With 003007 the cursor starts at its third character, so Z is
*> entered there after AB. With 002001, where no input item is, the cursor starts at the first item, which gets W. A
*> compiler that takes the item but not the character shows Z first; one that ignores the locator puts Z into the
*> first item. That the cursor is visible is seen on the terminal only. The test 2002-GR-9_2_4-p4 has no CURSOR
*> clause. The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rules: §2014:14.9.1.3 GR18, §2023:14.9.1.4 GR18, §2014:9.2.5 p1, §2023:9.2.5 p1,
*> §2014:9.2.4 p3, §2023:9.2.4 p3.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURINIT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 003007.
01  WS-CUR-X REDEFINES WS-CUR PIC X(6).
01  WS-A PIC X(4) VALUE SPACES.
01  WS-B PIC X(4) VALUE "ABCD".
01  WS-A1 PIC X(4) VALUE "????".
01  WS-B1 PIC X(4) VALUE "????".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(4) USING WS-A.
    05  LINE 3 COLUMN 5 PIC X(4) USING WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE WS-A TO WS-A1
    MOVE WS-B TO WS-B1
    MOVE 2001 TO WS-CUR
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "003007, FIRST ITEM=" WS-A1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "003007, SECOND ITEM=" WS-B1 (1:3) DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "002001, FIRST ITEM=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
