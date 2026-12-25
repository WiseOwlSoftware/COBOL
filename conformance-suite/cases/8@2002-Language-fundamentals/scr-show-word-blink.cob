*>--- conformance-case
*> id: scr-show-word-blink
*> rules: [2002-SR-8.10-T1.7, 2014-SR-8.10-T1.9, SR-8.10-T1.13, 2002-FMT-13.16.9.1, 2014-FMT-13.18.9.1, FMT-13.18.9.2,
*>     DOC-A.4.2-6, 2014-DOC-A.4.1-6, 2002-DOC-B.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-word-blink.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.10 Table 1 row 7: "BLINK | screen description entry and SET attribute statement". §2002:8.3.1.1.4 p1: "A
*> context-sensitive word is a COBOL word that is reserved only in the general formats in which it is specified."
*> In the screen description entry of F1 the word is written in its clause (BLINK), and in the working-storage section
*> it names a data item. The SET statement then turns the attribute off for the item (§2002:14.8.35.1 format 6: SET
*> screen-name-1 ATTRIBUTE BLINK OFF), the second context of the word. The screen record is displayed and accepted; the
*> keys ABC go to F1, which holds spaces, and the enter key ends the ACCEPT, so WS-T holds ABC, which the program moves
*> to the data item named BLINK. A compiler that reserves the word everywhere does not translate the data item, and one
*> that does not read the word as its clause does not translate the entry.
*> What the clause does on the terminal is not compared.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same row: §2014:8.10 Table 1 row 9, §2023:8.10 Table 1 row 13.
*> The entry also shows the general format of the clause, the one word BLINK: §2002:13.16.9.1, §2014:13.18.9.1,
*> §2023:13.18.9.2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWWBLNK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  BLINK PIC X(3) VALUE "???".
01  WS-T PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "ID:".
    05  F1 LINE 1 COLUMN 5 PIC X(3) BLINK TO WS-T.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1 END-DISPLAY
    SET F1 ATTRIBUTE BLINK OFF
    ACCEPT S1 END-ACCEPT
    MOVE WS-T TO BLINK
    MOVE SPACES TO RESULT-LINE
    STRING "DATA ITEM BLINK=" BLINK "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
