*>--- conformance-case
*> id: 2002-GR-12_2_6_3-15
*> rules: [2002-GR-12.2.6.3-15, 2002-GR-9.2.4-p1, 2002-GR-9.2.5-p2, 2014-GR-12.3.6.3-15, GR-12.3.7.4-15,
*>    2014-GR-9.2.4-p1, GR-9.2.4-p1, 2014-GR-9.2.5-p2, GR-9.2.5-p2, DOC-A.4.2-25, 2014-DOC-A.4.1-24, 2002-DOC-B.3-1,
*>    2002-GR-9.2.4-p4, 2014-GR-9.2.4-p4, GR-9.2.4-p4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-12_2_6_3-15.in
*> source-format: free
*>---
*> §2002:12.2.6.3 GR15: "The content of the data item referenced by data-name-1 specifies the position of the cursor
*> at the beginning of the execution of an ACCEPT screen statement. This content shall be updated by the execution of
*> a successful ACCEPT screen statement to indicate the position of the visible cursor upon termination." §2002:9.2.4
*> p1: the cursor indicates "the position on the screen at which keyboard operations will be displayed." By the rule
*> §2002:9.2.5 p2 the cursor locator is set to "the position of the visible cursor at the time the operator presses the
*> terminator key or a function key." The item holds line 5 and column 7 before the ACCEPT, the first column of the
*> second input item, so XY goes there. The enter key is pressed with the cursor after XY, at column 9. A compiler
*> that ignores the content puts XY into the first item; one that does not update it shows 005007. The standard input
*> holds the keys of the operator; a line end is the enter key.
*> §2002:9.2.4 p4 (§2014:9.2.4 p4, §2023:9.2.4 p4) says where the cursor starts: at the first elementary item with TO
*> or USING "unless the CURSOR clause is specified in the SPECIAL-NAMES paragraph, in which case the cursor is
*> positioned as specified in that clause." The first such item is the one in line 3, and XY goes to the one in line
*> 5.
*> The later texts have the same rules: §2014:12.3.6.3 GR15, §2023:12.3.7.4 GR15, §2014:9.2.4 p1, §2023:9.2.4 p1,
*> §2014:9.2.5 p2, §2023:9.2.5 p2.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURITEM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 005007.
01  WS-CUR-X REDEFINES WS-CUR PIC X(6).
01  WS-A PIC X(4) VALUE SPACES.
01  WS-B PIC X(4) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 3 COLUMN 2 PIC X(4) USING WS-A.
    05  LINE 5 COLUMN 7 PIC X(4) USING WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST ITEM=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM AT 005007=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CURSOR AT THE END=" WS-CUR-X DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
