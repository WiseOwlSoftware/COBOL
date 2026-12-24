*>--- conformance-case
*> id: 2002-GR-9_2_1-p1
*> rules: [2002-GR-9.2.1-p1, 2014-GR-9.2.1-p1, GR-9.2.1-p1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-9_2_1-p1.in
*> source-format: free
*>---
*> §2002:9.2.1 p1: "A screen is considered a grid of rows and columns, where the size of a column is one fixed-size
*> alphanumeric character position. There is a one-to-one correspondence between a column and a character in the
*> computer's alphanumeric coded character set." The input item starts at line 2, column 3. The operator keys 6
*> characters, a W and an i among them, and the enter key; the cursor then stands 6 columns further, at column 9 of
*> the same row. A compiler that gives a character another width shows another column. The standard input holds the
*> keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:9.2.1 p1, §2023:9.2.1 p1.
IDENTIFICATION DIVISION.
PROGRAM-ID. GRIDCOL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 0.
01  WS-CUR-X REDEFINES WS-CUR PIC X(6).
01  WS-A PIC X(8) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 3 PIC X(8) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ROW AND COLUMN=" WS-CUR-X DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
