*>--- conformance-case
*> id: scr-fmt-screen-description-entry-optional-words
*> rules: [2002-FMT-13.15.1, 2014-FMT-13.17.1, FMT-13.17.2,
*>    2002-GR-13.16.14.3-15, 2014-GR-13.18.14.3-15, GR-13.18.14.4-15,
*>    2002-GR-13.16.33.3-12, 2014-GR-13.18.35.3-12, GR-13.18.35.4-12]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-fmt-screen-description-entry-optional-words.in
*> source-format: free
*>---
*> §2002:13.15.1, the general formats of the screen description entry: the forms that the tests
*> scr-fmt-screen-description-entry and scr-fmt-screen-description-entry-occurs do not write. LINE and COLUMN with
*> NUMBER and no IS, and with IS and no NUMBER; PLUS, +, MINUS and - before an identifier; USAGE without IS; BLANK
*> ZERO without WHEN; ERASE LINE and ERASE SCREEN without END or OF.
*> S1, the elementary format. The position of its input item is the end of a chain of the forms of LINE and COLUMN.
*> WS-1 holds 1 and WS-2 holds 2, each item is one character, and COLUMN PLUS counts from the end of the item before
*> (§2002:13.16.14.3 GR15): A is in line 2 column 2, B in line 4 column 4, C in 5 and 6, D in 6 and 7, E in 5 and 5,
*> and the input item in line 4 column 3. The enter key ends the ACCEPT with no other key, so the cursor locator gets
*> that position (§2002:14.8.1.3 GR18, GR23): 004003.
*> S2, the group format: each form of LINE and COLUMN and USAGE without IS in a group entry. The keys go to its one
*> input item. The test shows of these entries that they are translated and that the record is accepted. S3 has the
*> other forms in elementary entries and is displayed. Its last two entries are group entries with LEADING and with
*> TRAILING SEPARATE, the phrase SIGN IS left out.
*> A compiler that lacks a form does not translate the program, and one that reads a form of LINE or COLUMN in S1
*> otherwise gives another position.
*> The later texts have the same formats: §2014:13.17.1, §2023:13.17.2.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBY005.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE ZERO.
01  WS-FIRST PIC 9(6) VALUE ZERO.
01  WS-1 PIC 9 VALUE 1.
01  WS-2 PIC 9 VALUE 2.
01  WS-0 PIC 9(2) VALUE 0.
01  WS-S PIC S9(2) VALUE -5.
01  WS-A PIC X VALUE "?".
01  WS-B PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE NUMBER 2 COLUMN NUMBER 2 VALUE "A".
    05  LINE IS 4 COLUMN IS 4 VALUE "B".
    05  LINE PLUS WS-1 COLUMN PLUS WS-2 VALUE "C".
    05  LINE + WS-1 COLUMN + WS-1 VALUE "D".
    05  LINE MINUS WS-1 COLUMN MINUS WS-2 VALUE "E".
    05  LINE - WS-1 COLUMN - WS-2 PIC X USING WS-A.
01  S2.
    05  LINE NUMBER 2 COLUMN NUMBER 2 USAGE DISPLAY.
        10  VALUE "A".
    05  LINE IS 4 COLUMN IS 4.
        10  VALUE "B".
    05  LINE PLUS WS-1 COLUMN PLUS WS-2.
        10  VALUE "C".
    05  LINE + WS-1 COLUMN + WS-1.
        10  VALUE "D".
    05  LINE MINUS WS-1 COLUMN MINUS WS-2.
        10  VALUE "E".
    05  LINE - WS-1 COLUMN - WS-2.
        10  PIC X(2) TO WS-B.
01  S3.
    05  LINE 1 COLUMN 1 PIC 9(2) FROM WS-0 USAGE DISPLAY BLANK ZERO.
    05  LINE 2 COLUMN 1 ERASE LINE VALUE "L".
    05  LINE 3 COLUMN 1 ERASE SCREEN VALUE "S".
    05  LINE 4 COLUMN 1 LEADING.
        10  PIC S9(2) FROM WS-S.
    05  LINE 5 COLUMN 1 TRAILING SEPARATE.
        10  PIC S9(2) FROM WS-S.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE WS-CUR TO WS-FIRST
    MOVE ZERO TO WS-CUR
    ACCEPT S2 END-ACCEPT
    DISPLAY S3 END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "ELEMENTARY ENTRIES, THE INPUT ITEM IS AT=" WS-FIRST "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "GROUP ENTRIES, KEYED=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
