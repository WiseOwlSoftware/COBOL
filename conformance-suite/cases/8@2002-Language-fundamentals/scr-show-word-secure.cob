*>--- conformance-case
*> id: scr-show-word-secure
*> rules: [2002-SR-8.10-T1.46, 2014-SR-8.10-T1.61, SR-8.10-T3.13, 2002-FMT-13.16.48.1, 2014-FMT-13.18.50.1,
*>    FMT-13.18.50.2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-word-secure.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.10 Table 1 row 46: "SECURE | screen description entry". §2002:8.3.1.1.4 p1: "A context-sensitive word is a
*> COBOL word that is reserved only in the general formats in which it is specified."
*> In the screen description entry of F1 the word is written in its clause (SECURE), and in the working-storage section
*> it names a data item. The screen record is displayed and accepted; the keys ABC go to F1, which holds spaces, and
*> the enter key ends the ACCEPT, so WS-T holds ABC, which the program moves to the data item named SECURE. A compiler
*> that reserves the word everywhere does not translate the data item, and one that does not read the word as its
*> clause does not translate the entry.
*> What the clause does on the terminal is not compared.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same row: §2014:8.10 Table 1 row 61, §2023:8.10 Table 3 row 13.
*> The entry also shows the general format of the clause, the one word SECURE: §2002:13.16.48.1, §2014:13.18.50.1,
*> §2023:13.18.50.2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWWSEC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  SECURE PIC X(3) VALUE "???".
01  WS-T PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "ID:".
    05  F1 LINE 1 COLUMN 5 PIC X(3) SECURE TO WS-T.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1 END-DISPLAY
    ACCEPT S1 END-ACCEPT
    MOVE WS-T TO SECURE
    MOVE SPACES TO RESULT-LINE
    STRING "DATA ITEM SECURE=" SECURE "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
