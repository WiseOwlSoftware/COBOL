*>--- conformance-case
*> id: scr-fmt-cursor-and-crt-status-without-is
*> rules: [2002-FMT-12.2.6.1]
*> accept: [2002]
*> requires: [A.4.2]
*> stdin: scr-fmt-cursor-and-crt-status-without-is.in
*> source-format: free
*>---
*> §2002:12.2.6.1, the CURSOR clause and the CRT STATUS clause of one SPECIAL-NAMES paragraph, each without the
*> optional word IS, in the sequence the format prints: CURSOR first. The later formats print CRT STATUS first, so the
*> program is one of 2002 alone; the tests scr-fmt-cursor-without-is and scr-fmt-crt-status-without-is have one clause
*> each and hold for every edition.
*> Both clauses act. The cursor locator holds 002001, the start of the second input field, so the key X goes to the
*> second data item (§2002:14.8.1.3 GR18 b), and after the ACCEPT it holds 002002, the position behind that key when
*> the enter key was pressed (§2002:9.2.5). The CRT status of the normal termination is 0000 (§2002:9.2.3). A compiler
*> that lacks the form of either clause does not translate the program, and one that skips a clause leaves X in the
*> first item or the question marks in the last line. The standard input holds the keys of the operator; a line end is
*> the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFMCCS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR WS-CUR
    CRT STATUS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 002001.
01  WS-CUR-X REDEFINES WS-CUR PIC X(6).
01  WS-CRT PIC X(4) VALUE "????".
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
    STRING "FIELDS=" WS-A "/" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CURSOR=" WS-CUR-X DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CRT STATUS=" WS-CRT "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
