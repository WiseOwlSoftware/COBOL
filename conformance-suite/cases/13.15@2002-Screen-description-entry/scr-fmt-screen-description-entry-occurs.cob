*>--- conformance-case
*> id: scr-fmt-screen-description-entry-occurs
*> rules: [2002-FMT-13.15.1, 2014-FMT-13.17.1, FMT-13.17.2, DOC-A.4.2-20, 2014-DOC-A.4.1-20]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-fmt-screen-description-entry-occurs.in
*> source-format: free
*>---
*> §2002:13.15.1, the OCCURS clause of the two formats of the screen description entry: OCCURS integer-5 TIMES in
*> a group entry and OCCURS integer-5 without the optional word TIMES in an elementary entry. Each table has two
*> occurrences of one position, and its data table holds spaces (§2002:13.16.36.2 SR12: the same number of
*> occurrences; §2002:13.16.59.2 SR4: the identifier without a subscript). The keys AB go to the two occurrences
*> of the group's item and CD to those of the elementary one: an AUTO clause moves the cursor on after each
*> (§2002:13.16.3.2 GR4), and the last one ends the statement (§2002:13.16.3.2 GR5). Corresponding elements are
*> transferred (§2002:13.16.36.3 GR5). A compiler that lacks a form does not translate the program.
*> The two formats are item 20 of the lists of the optional elements, "Screen description entry, format 1: group;
*> format 2: elementary" (§2014:A.4.1, §2023:A.4.2): a compiler that has the facility has the OCCURS clause of both.
*> The later texts have the same formats: §2014:13.17.1, §2023:13.17.2.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFMSDO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-TABLE-G.
    05  WS-G PIC X OCCURS 2 TIMES.
01  WS-TABLE-E.
    05  WS-E PIC X OCCURS 2 TIMES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1 AUTO.
    05  LINE 1 COLUMN 1 VALUE ">".
    05  COLUMN PLUS 1 OCCURS 2 TIMES.
        10  PIC X USING WS-G.
    05  LINE 2 COLUMN 1 VALUE ">".
    05  COLUMN PLUS 1 PIC X USING WS-E OCCURS 2.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE SPACES TO WS-TABLE-G WS-TABLE-E
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "GROUP WITH TIMES=" WS-TABLE-G "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ELEMENTARY WITHOUT TIMES=" WS-TABLE-E "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
