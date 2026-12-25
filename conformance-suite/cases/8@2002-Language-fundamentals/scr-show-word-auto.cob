*>--- conformance-case
*> id: scr-show-word-auto
*> rules: [2002-SR-8.10-T1.3, 2014-SR-8.10-T1.3, SR-8.10-T1.6, 2002-FMT-13.16.3.1, 2014-FMT-13.18.3.1, FMT-13.18.3.2,
*>     DOC-A.4.2-2, 2014-DOC-A.4.1-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-word-auto.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.10 Table 1 row 3: "AUTO | screen description entry". §2002:8.3.1.1.4 p1: "A context-sensitive word is a
*> COBOL word that is reserved only in the general formats in which it is specified."
*> In the two screen description entries AUTO is the clause, and in the working-storage section it names a data item.
*> The clause acts: the cursor goes to the next input field once data is keyed into the last character of a field
*> (§2002:13.16.3.2 GR4), so the keys ABCDE give ABC in the field of three and DE in the field of two. A compiler that
*> reads the word in the entries as anything but the clause leaves the second field without its keys. A compiler that
*> reserves the word everywhere does not translate the data item AUTO, whose content the last result line shows.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same row: §2014:8.10 Table 1 row 3, §2023:8.10 Table 1 row 6.
*> The entry also shows the general format of the clause, the one word AUTO: §2002:13.16.3.1, §2014:13.18.3.1,
*> §2023:13.18.3.2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWWAUTO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  AUTO PIC X(6) VALUE "??????".
01  WS-A PIC X(3) VALUE "???".
01  WS-B PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) AUTO TO WS-A.
    05  LINE 2 COLUMN 1 PIC X(2) AUTO TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    STRING WS-A "/" WS-B DELIMITED BY SIZE INTO AUTO
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST FIELD=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND FIELD=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DATA ITEM AUTO=" AUTO "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
