*>--- conformance-case
*> id: scr-show-word-erase
*> rules: [2002-SR-8.10-T1.15, 2014-SR-8.10-T1.19, SR-8.10-T1.26]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-word-erase.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.10 Table 1 row 15: "ERASE | screen description entry". §2002:8.3.1.1.4 p1: "A context-sensitive word is a
*> COBOL word that is reserved only in the general formats in which it is specified."
*> In the screen description entry of F1 the word is written in its clause (ERASE END OF LINE), and in the
*> working-storage section it names a data item. The screen record is displayed and accepted; the keys ABC go to F1,
*> which holds spaces, and the enter key ends the ACCEPT, so WS-T holds ABC, which the program moves to the data item
*> named ERASE. A compiler that reserves the word everywhere does not translate the data item, and one that does not
*> read the word as its clause does not translate the entry.
*> What the clause does on the terminal is not compared.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same row: §2014:8.10 Table 1 row 19, §2023:8.10 Table 1 row 26.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWWERAS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  ERASE PIC X(3) VALUE "???".
01  WS-T PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "ID:".
    05  F1 LINE 1 COLUMN 5 PIC X(3) ERASE END OF LINE TO WS-T.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1 END-DISPLAY
    ACCEPT S1 END-ACCEPT
    MOVE WS-T TO ERASE
    MOVE SPACES TO RESULT-LINE
    STRING "DATA ITEM ERASE=" ERASE "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
