*>--- conformance-case
*> id: scr-legal-line-column-item-of-each-section
*> rules: [2002-SR-13.16.33.2-12, 2014-SR-13.18.35.2-12, SR-13.18.35.3-12, 2002-SR-13.16.14.2-12,
*>    2014-SR-13.18.14.2-12, SR-13.18.14.3-12]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-line-column-item-of-each-section.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.33.2 SR12 and §2002:13.16.14.2 SR12, of the LINE and the COLUMN clause: "Identifier-1 shall be
*> described in the file, working-storage, local-storage, or linkage section as an elementary unsigned integer data
*> item." The legal side: the program SLGLCS has four records whose input item takes its line and its column from two
*> items of the file section (S1), of the working-storage section (S2), of the local-storage section (S3) and of the
*> linkage section (S4); the program SLGLCM calls it with two items that hold 8 and 9. The operands are unsigned
*> integers of one to four digits. S5 writes the two working-storage items after PLUS: its item is 4 lines below line
*> 1 and 5 columns after column 2, where the literal AB ends (§2002:13.16.33.3 GR12, §2002:13.16.14.3 GR15).
*> The position of an input item is read from the cursor locator: the enter key ends each ACCEPT with no other key,
*> so the cursor is where the statement puts it, at the start of the first input item (§2002:14.8.1.3 GR18: the
*> locator holds zeros, no position of an input item), and §2002:14.8.1.3 GR23: "It shall be updated to give the line
*> and column position of the cursor when the ACCEPT terminates." The first three characters are the line and the
*> last three the column (§2002:9.2.5).
*> A compiler that refuses an operand of one of the sections does not translate the program, and one that does not
*> read the item of a section gives another position.
*> The file is open while the ACCEPT executes: §2002:14.8.26.3 GR3: "The successful execution of an OPEN statement
*> makes the associated record area available to the runtime element."
*> The later texts have the same rule: §2014:13.18.35.2 SR12, §2014:13.18.14.2 SR12, §2023:13.18.35.3 SR12,
*> §2023:13.18.14.3 SR12.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGLCM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-PARM-L PIC 9(3) VALUE 8.
01  WS-PARM-C PIC 9(3) VALUE 9.
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SLGLCS" USING WS-PARM-L WS-PARM-C
    STOP RUN.
END PROGRAM SLGLCM.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGLCS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "SLGLCS.TMP".
DATA DIVISION.
FILE SECTION.
FD  F1.
01  F1-REC.
    05  F1-L PIC 9(3).
    05  F1-C PIC 9(3).
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE ZERO.
01  WS-L PIC 9(4) VALUE 4.
01  WS-C PIC 9(2) VALUE 5.
01  WS-T PIC X VALUE SPACE.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
LOCAL-STORAGE SECTION.
01  LS-L PIC 9 VALUE 6.
01  LS-C PIC 9(3) VALUE 7.
LINKAGE SECTION.
01  LK-L PIC 9(3).
01  LK-C PIC 9(3).
SCREEN SECTION.
01  S1.
    05  LINE F1-L COLUMN F1-C PIC X TO WS-T.
01  S2.
    05  LINE WS-L COLUMN WS-C PIC X TO WS-T.
01  S3.
    05  LINE LS-L COLUMN LS-C PIC X TO WS-T.
01  S4.
    05  LINE LK-L COLUMN LK-C PIC X TO WS-T.
01  S5.
    05  LINE 1 COLUMN 1 VALUE "AB".
    05  LINE PLUS WS-L COLUMN PLUS WS-C PIC X TO WS-T.
PROCEDURE DIVISION USING LK-L LK-C.
MAIN-PARA.
    OPEN OUTPUT F1
    MOVE 2 TO F1-L
    MOVE 3 TO F1-C
    ACCEPT S1 END-ACCEPT
    CLOSE F1
    MOVE SPACES TO RESULT-LINE
    STRING "ITEMS OF THE FILE SECTION=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ITEMS OF THE WORKING-STORAGE SECTION=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S3 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ITEMS OF THE LOCAL-STORAGE SECTION=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S4 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ITEMS OF THE LINKAGE SECTION=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE ZERO TO WS-CUR
    ACCEPT S5 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ITEMS AFTER PLUS=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    GOBACK.
END PROGRAM SLGLCS.
