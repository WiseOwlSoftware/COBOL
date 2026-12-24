*>--- conformance-case
*> id: 2002-GR-9_2_5-p3
*> rules: [2002-GR-9.2.5-p3, 2014-GR-9.2.5-p3, GR-9.2.5-p3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-9_2_5-p3.in
*> source-format: free
*>---
*> §2002:9.2.5 p3: "The first three characters represent a three-digit number giving the line number, the topmost
*> line being 001. The second three characters represent a three-digit number giving the column number, the first
*> column number being 001." The first input item starts at line 5, column 3 and the second at line 3, column 5. The
*> locator 003005 starts the cursor in the second one, which gets XY, and the enter key is pressed at line 3, column
*> 7. A compiler that takes the column first puts XY into the first item; one that counts lines or columns from 0
*> shows another locator. The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:9.2.5 p3, §2023:9.2.5 p3.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURLOC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR.
    05  CUR-LINE PIC 9(3) VALUE 3.
    05  CUR-COLUMN PIC 9(3) VALUE 5.
01  WS-A PIC X(4) VALUE SPACES.
01  WS-B PIC X(4) VALUE SPACES.
01  E-LINE PIC ZZ9.
01  E-COLUMN PIC ZZ9.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 5 COLUMN 3 PIC X(4) USING WS-A.
    05  LINE 3 COLUMN 5 PIC X(4) USING WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE CUR-LINE TO E-LINE
    MOVE CUR-COLUMN TO E-COLUMN
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM AT LINE 5=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM AT LINE 3=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE " E-LINE " COLUMN " E-COLUMN DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
