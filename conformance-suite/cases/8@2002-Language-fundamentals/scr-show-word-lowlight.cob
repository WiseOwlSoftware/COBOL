*>--- conformance-case
*> id: scr-show-word-lowlight
*> rules: [2002-SR-8.10-T1.32, 2014-SR-8.10-T1.41, SR-8.10-T2.22, 2002-FMT-13.16.34.1, 2014-FMT-13.18.36.1,
*>     FMT-13.18.36.2, DOC-A.4.2-17, 2014-DOC-A.4.1-17, 2002-DOC-B.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-word-lowlight.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.10 Table 1 row 32: "LOWLIGHT | screen description entry and SET attribute statement". §2002:8.3.1.1.4 p1: "A
*> context-sensitive word is a COBOL word that is reserved only in the general formats in which it is specified."
*> In the screen description entry of F1 the word is written in its clause (LOWLIGHT), and in the working-storage
*> section it names a data item. The SET statement then turns the attribute off for the item (§2002:14.8.35.1 format 6:
*> SET screen-name-1 ATTRIBUTE LOWLIGHT OFF), the second context of the word. The screen record is displayed and
*> accepted; the keys ABC go to F1, which holds spaces, and the enter key ends the ACCEPT, so WS-T holds ABC, which the
*> program moves to the data item named LOWLIGHT. A compiler that reserves the word everywhere does not translate the
*> data item, and one that does not read the word as its clause does not translate the entry.
*> What the clause does on the terminal is not compared.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same row: §2014:8.10 Table 1 row 41, §2023:8.10 Table 2 row 22.
*> The entry also shows the general format of the clause, the one word LOWLIGHT: §2002:13.16.34.1, §2014:13.18.36.1,
*> §2023:13.18.36.2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWWLOW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  LOWLIGHT PIC X(3) VALUE "???".
01  WS-T PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "ID:".
    05  F1 LINE 1 COLUMN 5 PIC X(3) LOWLIGHT TO WS-T.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1 END-DISPLAY
    SET F1 ATTRIBUTE LOWLIGHT OFF
    ACCEPT S1 END-ACCEPT
    MOVE WS-T TO LOWLIGHT
    MOVE SPACES TO RESULT-LINE
    STRING "DATA ITEM LOWLIGHT=" LOWLIGHT "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
