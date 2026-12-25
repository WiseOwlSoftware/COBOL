*>--- conformance-case
*> id: scr-legal-from-item-of-each-section
*> rules: [2002-SR-13.16.23.2-1, 2014-SR-13.18.25.2-1, SR-13.18.25.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-from-item-of-each-section.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.23.2 SR1: "Identifier-1 shall be defined in the file, working-storage, local-storage, or linkage
*> section." The legal side: the program SLGFRS has four screen items with a FROM clause, and the four operands are
*> an item of its file section, of its working-storage section, of its local-storage section and of its linkage
*> section; the program SLGFRM calls it with an item that holds LNK. Each screen item also has a TO clause. The enter
*> key ends the ACCEPT with no other key, so each screen item has the content of its FROM item as initial value
*> (§2002:14.8.1.3 GR13) and gives it to its TO item (§2002:14.8.1.3 GR22). A compiler that refuses an operand of one
*> of the sections does not translate the program, and one that does not reach the item of a section leaves the
*> question marks or gives another value.
*> The file is open while the ACCEPT executes: §2002:14.8.26.3 GR3: "The successful execution of an OPEN statement
*> makes the associated record area available to the runtime element."
*> The later texts have the same rule: §2014:13.18.25.2 SR1, §2023:13.18.25.3 SR1.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGFRM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-PARM PIC X(3) VALUE "LNK".
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SLGFRS" USING WS-PARM
    STOP RUN.
END PROGRAM SLGFRM.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGFRS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "SLGFRS.TMP".
DATA DIVISION.
FILE SECTION.
FD  F1.
01  F1-REC.
    05  F1-ITEM PIC X(3).
WORKING-STORAGE SECTION.
01  WS-ITEM PIC X(3) VALUE "WRK".
01  WS-T1 PIC X(3) VALUE "???".
01  WS-T2 PIC X(3) VALUE "???".
01  WS-T3 PIC X(3) VALUE "???".
01  WS-T4 PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
LOCAL-STORAGE SECTION.
01  LS-ITEM PIC X(3) VALUE "LOC".
LINKAGE SECTION.
01  LK-ITEM PIC X(3).
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) FROM F1-ITEM TO WS-T1.
    05  LINE 2 COLUMN 1 PIC X(3) FROM WS-ITEM TO WS-T2.
    05  LINE 3 COLUMN 1 PIC X(3) FROM LS-ITEM TO WS-T3.
    05  LINE 4 COLUMN 1 PIC X(3) FROM LK-ITEM TO WS-T4.
PROCEDURE DIVISION USING LK-ITEM.
MAIN-PARA.
    OPEN OUTPUT F1
    MOVE "FIL" TO F1-ITEM
    ACCEPT S1 END-ACCEPT
    CLOSE F1
    MOVE SPACES TO RESULT-LINE
    STRING "FROM AN ITEM OF THE FILE SECTION=" WS-T1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FROM AN ITEM OF THE WORKING-STORAGE SECTION=" WS-T2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FROM AN ITEM OF THE LOCAL-STORAGE SECTION=" WS-T3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FROM AN ITEM OF THE LINKAGE SECTION=" WS-T4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    GOBACK.
END PROGRAM SLGFRS.
