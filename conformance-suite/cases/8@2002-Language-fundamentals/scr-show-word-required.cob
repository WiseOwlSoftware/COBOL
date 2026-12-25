*>--- conformance-case
*> id: scr-show-word-required
*> rules: [2002-SR-8.10-T1.43, 2014-SR-8.10-T1.57, SR-8.10-T3.9, 2002-FMT-13.16.45.1, 2014-FMT-13.18.47.1,
*>    FMT-13.18.47.2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-word-required.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.10 Table 1 row 43: "REQUIRED | screen description entry". §2002:8.3.1.1.4 p1: "A context-sensitive word is a
*> COBOL word that is reserved only in the general formats in which it is specified."
*> In the screen description entry of F1 the word is written in its clause (REQUIRED), and in the working-storage
*> section it names a data item. The screen record is displayed and accepted; the keys ABC go to F1, which holds
*> spaces, and the enter key ends the ACCEPT, so WS-T holds ABC, which the program moves to the data item named
*> REQUIRED. A compiler that reserves the word everywhere does not translate the data item, and one that does not read
*> the word as its clause does not translate the entry.
*> What the clause does on the terminal is not compared.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same row: §2014:8.10 Table 1 row 57, §2023:8.10 Table 3 row 9.
*> The entry also shows the general format of the clause, the one word REQUIRED: §2002:13.16.45.1, §2014:13.18.47.1,
*> §2023:13.18.47.2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWWREQ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  REQUIRED PIC X(3) VALUE "???".
01  WS-T PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "ID:".
    05  F1 LINE 1 COLUMN 5 PIC X(3) REQUIRED TO WS-T.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1 END-DISPLAY
    ACCEPT S1 END-ACCEPT
    MOVE WS-T TO REQUIRED
    MOVE SPACES TO RESULT-LINE
    STRING "DATA ITEM REQUIRED=" REQUIRED "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
