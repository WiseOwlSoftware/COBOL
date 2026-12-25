*>--- conformance-case
*> id: scr-legal-using-item-of-each-section
*> rules: [2002-SR-13.16.59.2-3, 2014-SR-13.18.61.2-3, SR-13.18.61.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-using-item-of-each-section.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.59.2 SR3: "Identifier-1 shall be defined in the file, working-storage, local-storage, or linkage
*> section." The legal side: the program SLGUSS has five screen items with a USING clause, and the operands are an
*> item of its file section, of its working-storage section and of its local-storage section, a group of two items of
*> its working-storage section, and an item of its linkage section; the program SLGUSM calls it with an item that
*> holds spaces. Every operand holds spaces, so the keys of the first ACCEPT go to positions that hold spaces: AB,
*> CD, EF and GH fill the first four items, whose AUTO clause moves the cursor on (§2002:13.16.3.2 GR4), I goes to
*> the fifth, and the enter key ends the statement. Each screen item gives its content to its USING item
*> (§2002:14.8.1.3 GR22). The second ACCEPT of the same record is ended by the enter key with no other key: each
*> screen item has the content of its USING item as initial value (§2002:14.8.1.3 GR13) and gives it back, so the
*> items keep the keys of the first. A compiler that refuses an operand of one of the sections does not translate the
*> program; one that does not write to the item of a section leaves its spaces, and one that does not read it gives
*> spaces in the second ACCEPT.
*> The file is open while the ACCEPT executes: §2002:14.8.26.3 GR3: "The successful execution of an OPEN statement
*> makes the associated record area available to the runtime element."
*> The later texts have the same sentence and a second one: "Identifier-1 shall not specify a variable-length group."
*> (§2014:13.18.61.2 SR3, §2023:13.18.61.3 SR3). The group of this test has a fixed length.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGUSM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-PARM PIC X(2) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SLGUSS" USING WS-PARM
    MOVE SPACES TO RESULT-LINE
    STRING "THE ITEM OF THE CALLING PROGRAM=" WS-PARM "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
END PROGRAM SLGUSM.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGUSS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "SLGUSS.TMP".
DATA DIVISION.
FILE SECTION.
FD  F1.
01  F1-REC.
    05  F1-ITEM PIC X(2).
WORKING-STORAGE SECTION.
01  WS-ITEM PIC X(2) VALUE SPACES.
01  WS-GROUP.
    05  WS-G1 PIC X VALUE SPACE.
    05  WS-G2 PIC X VALUE SPACE.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
LOCAL-STORAGE SECTION.
01  LS-ITEM PIC X(2) VALUE SPACES.
LINKAGE SECTION.
01  LK-ITEM PIC X(2).
SCREEN SECTION.
01  S1 AUTO.
    05  LINE 1 COLUMN 1 PIC X(2) USING F1-ITEM.
    05  LINE 2 COLUMN 1 PIC X(2) USING WS-ITEM.
    05  LINE 3 COLUMN 1 PIC X(2) USING LS-ITEM.
    05  LINE 4 COLUMN 1 PIC X(2) USING WS-GROUP.
    05  LINE 5 COLUMN 1 PIC X(2) USING LK-ITEM.
PROCEDURE DIVISION USING LK-ITEM.
MAIN-PARA.
    OPEN OUTPUT F1
    MOVE SPACES TO F1-ITEM
    ACCEPT S1 END-ACCEPT
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "USING AN ITEM OF THE FILE SECTION=" F1-ITEM "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    CLOSE F1
    MOVE SPACES TO RESULT-LINE
    STRING "USING AN ITEM OF THE WORKING-STORAGE SECTION=" WS-ITEM "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "USING AN ITEM OF THE LOCAL-STORAGE SECTION=" LS-ITEM "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "USING A GROUP OF FIXED LENGTH=" WS-G1 "/" WS-G2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "USING AN ITEM OF THE LINKAGE SECTION=" LK-ITEM "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    GOBACK.
END PROGRAM SLGUSS.
