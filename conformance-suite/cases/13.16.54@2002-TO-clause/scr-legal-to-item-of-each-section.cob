*>--- conformance-case
*> id: scr-legal-to-item-of-each-section
*> rules: [2002-SR-13.16.54.2-2, 2014-SR-13.18.56.2-2, SR-13.18.56.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-to-item-of-each-section.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.54.2 SR2: "Identifier-1 shall be defined in the file, working-storage, local-storage, or linkage
*> section." The legal side: the program SLGTOS has five screen items with a TO clause, and the operands are an item
*> of its file section, of its working-storage section and of its local-storage section, a group of two items of its
*> working-storage section, and an item of its linkage section; the program SLGTOM calls it with an item that holds
*> question marks. A screen item with TO alone holds spaces (§2002:14.8.1.3 GR13), so the keys go to positions that
*> hold spaces: AB, CD, EF and GH fill the first four items, whose AUTO clause moves the cursor on (§2002:13.16.3.2
*> GR4), I goes to the fifth, and the enter key ends the statement. Each screen item gives its content to its TO item
*> (§2002:14.8.1.3 GR22); the last result line is written by the calling program from its own item. A compiler that
*> refuses an operand of one of the sections does not translate the program, and one that does not reach the item of
*> a section leaves the question marks.
*> The file is open while the ACCEPT executes: §2002:14.8.26.3 GR3: "The successful execution of an OPEN statement
*> makes the associated record area available to the runtime element."
*> The later texts have the same sentence and a second one: "Identifier-1 shall not specify a variable-length group."
*> (§2014:13.18.56.2 SR2, §2023:13.18.56.3 SR2). The group of this test has a fixed length, and it takes the two keys
*> in its two items.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGTOM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-PARM PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SLGTOS" USING WS-PARM
    MOVE SPACES TO RESULT-LINE
    STRING "THE ITEM OF THE CALLING PROGRAM=" WS-PARM "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
END PROGRAM SLGTOM.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGTOS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "SLGTOS.TMP".
DATA DIVISION.
FILE SECTION.
FD  F1.
01  F1-REC.
    05  F1-ITEM PIC X(2).
WORKING-STORAGE SECTION.
01  WS-ITEM PIC X(2) VALUE "??".
01  WS-GROUP.
    05  WS-G1 PIC X VALUE "?".
    05  WS-G2 PIC X VALUE "?".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
LOCAL-STORAGE SECTION.
01  LS-ITEM PIC X(2) VALUE "??".
LINKAGE SECTION.
01  LK-ITEM PIC X(2).
SCREEN SECTION.
01  S1 AUTO.
    05  LINE 1 COLUMN 1 PIC X(2) TO F1-ITEM.
    05  LINE 2 COLUMN 1 PIC X(2) TO WS-ITEM.
    05  LINE 3 COLUMN 1 PIC X(2) TO LS-ITEM.
    05  LINE 4 COLUMN 1 PIC X(2) TO WS-GROUP.
    05  LINE 5 COLUMN 1 PIC X(2) TO LK-ITEM.
PROCEDURE DIVISION USING LK-ITEM.
MAIN-PARA.
    OPEN OUTPUT F1
    MOVE "??" TO F1-ITEM
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "TO AN ITEM OF THE FILE SECTION=" F1-ITEM "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    CLOSE F1
    MOVE SPACES TO RESULT-LINE
    STRING "TO AN ITEM OF THE WORKING-STORAGE SECTION=" WS-ITEM "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "TO AN ITEM OF THE LOCAL-STORAGE SECTION=" LS-ITEM "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "TO A GROUP OF FIXED LENGTH=" WS-G1 "/" WS-G2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "TO AN ITEM OF THE LINKAGE SECTION=" LK-ITEM "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    GOBACK.
END PROGRAM SLGTOS.
