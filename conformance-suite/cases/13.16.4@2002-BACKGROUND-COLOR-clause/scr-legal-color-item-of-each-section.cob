*>--- conformance-case
*> id: scr-legal-color-item-of-each-section
*> rules: [2002-SR-13.16.4.2-1, 2014-SR-13.18.4.2-1, SR-13.18.4.3-1, 2002-SR-13.16.21.2-1,
*>    2014-SR-13.18.23.2-1, SR-13.18.23.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-color-item-of-each-section.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.4.2 SR1 and §2002:13.16.21.2 SR1, of the BACKGROUND-COLOR and the FOREGROUND-COLOR clause:
*> "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage section as an unsigned
*> integer data item." The legal side: the program SLGCLS has four input items with a BACKGROUND-COLOR clause and
*> four with a FOREGROUND-COLOR clause, and the operands of each clause are an item of its file section, of its
*> working-storage section, of its local-storage section and of its linkage section; the program SLGCLM calls it with
*> two items. The operands are unsigned integers of one, two and four digits, and each holds a color number of 0 to 7
*> (§2002:13.16.4.3 GR1, §2002:13.16.21.3 GR1). A screen item with TO alone holds spaces (§2002:14.8.1.3 GR13): the
*> keys A to G fill the first seven items, whose AUTO clause moves the cursor on (§2002:13.16.3.2 GR4), H goes to the
*> eighth, and the enter key ends the statement. A compiler that refuses an operand of one of the sections does not
*> translate the program, and one that drops an entry whose color is an item of a section leaves its question mark.
*> The color a terminal shows is not a thing a program reads, so the result lines hold the keys alone.
*> The file is open while the ACCEPT executes: §2002:14.8.26.3 GR3: "The successful execution of an OPEN statement
*> makes the associated record area available to the runtime element."
*> The later texts have the same rule: §2014:13.18.4.2 SR1, §2014:13.18.23.2 SR1, §2023:13.18.4.3 SR1,
*> §2023:13.18.23.3 SR1.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGCLM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-PARM-B PIC 9(2) VALUE 4.
01  WS-PARM-F PIC 9(2) VALUE 3.
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SLGCLS" USING WS-PARM-B WS-PARM-F
    STOP RUN.
END PROGRAM SLGCLM.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGCLS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "SLGCLS.TMP".
DATA DIVISION.
FILE SECTION.
FD  F1.
01  F1-REC.
    05  F1-B PIC 9.
    05  F1-F PIC 9.
WORKING-STORAGE SECTION.
01  WS-B PIC 9(4) VALUE 2.
01  WS-F PIC 9(4) VALUE 6.
01  WS-T.
    05  WS-T1 PIC X VALUE "?".
    05  WS-T2 PIC X VALUE "?".
    05  WS-T3 PIC X VALUE "?".
    05  WS-T4 PIC X VALUE "?".
    05  WS-T5 PIC X VALUE "?".
    05  WS-T6 PIC X VALUE "?".
    05  WS-T7 PIC X VALUE "?".
    05  WS-T8 PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
LOCAL-STORAGE SECTION.
01  LS-B PIC 9 VALUE 3.
01  LS-F PIC 9 VALUE 5.
LINKAGE SECTION.
01  LK-B PIC 9(2).
01  LK-F PIC 9(2).
SCREEN SECTION.
01  S1 AUTO.
    05  LINE 1 COLUMN 1 PIC X TO WS-T1 BACKGROUND-COLOR F1-B.
    05  LINE 2 COLUMN 1 PIC X TO WS-T2 BACKGROUND-COLOR WS-B.
    05  LINE 3 COLUMN 1 PIC X TO WS-T3 BACKGROUND-COLOR LS-B.
    05  LINE 4 COLUMN 1 PIC X TO WS-T4 BACKGROUND-COLOR LK-B.
    05  LINE 5 COLUMN 1 PIC X TO WS-T5 FOREGROUND-COLOR F1-F.
    05  LINE 6 COLUMN 1 PIC X TO WS-T6 FOREGROUND-COLOR WS-F.
    05  LINE 7 COLUMN 1 PIC X TO WS-T7 FOREGROUND-COLOR LS-F.
    05  LINE 8 COLUMN 1 PIC X(2) TO WS-T8 FOREGROUND-COLOR LK-F.
PROCEDURE DIVISION USING LK-B LK-F.
MAIN-PARA.
    OPEN OUTPUT F1
    MOVE 1 TO F1-B
    MOVE 7 TO F1-F
    ACCEPT S1 END-ACCEPT
    CLOSE F1
    MOVE SPACES TO RESULT-LINE
    STRING "BACKGROUND, ITEMS OF THE FOUR SECTIONS=" WS-T1 WS-T2 WS-T3 WS-T4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FOREGROUND, ITEMS OF THE FOUR SECTIONS=" WS-T5 WS-T6 WS-T7 WS-T8 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    GOBACK.
END PROGRAM SLGCLS.
