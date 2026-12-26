*>--- conformance-case
*> id: scr-fmt-crt-status-without-is
*> rules: [2002-FMT-12.2.6.1, 2014-FMT-12.3.6.1, FMT-12.3.7.2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-fmt-crt-status-without-is.in
*> source-format: free
*>---
*> §2002:12.2.6.1, the CRT STATUS clause of the SPECIAL-NAMES paragraph without the optional word IS. The clause
*> acts: the key X and the enter key are a normal termination of the ACCEPT, so the data item the clause names
*> holds 0000 (§2002:9.2.3). A compiler that lacks the form does not translate the program, and one that does
*> not set the CRT status leaves the question marks.
*> The called program has the CURSOR clause without IS. The item it names holds line 2 column 1, the start of the
*> second input item, so the key Y goes there (§2002:14.8.1.3 GR18). The clauses are in two programs because the
*> order of the two in the paragraph is not the same in the three texts.
*> The later texts have the same clause: §2014:12.3.6.1, §2023:12.3.7.2.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFMCRT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-A PIC X(2) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(2) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CRT STATUS=" WS-CRT "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    CALL "RBY013" END-CALL
    STOP RUN.
END PROGRAM SFMCRT.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBY013.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 002001.
01  WS-A PIC X(2) VALUE SPACES.
01  WS-B PIC X(2) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(2) USING WS-A.
    05  LINE 2 COLUMN 1 PIC X(2) USING WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "CURSOR, FIRST ITEM=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CURSOR, SECOND ITEM=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    GOBACK.
END PROGRAM RBY013.
