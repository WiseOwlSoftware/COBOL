*>--- conformance-case
*> id: scr-fmt-cursor-and-crt-status-without-is
*> rules: [2002-FMT-12.2.6.1, 2014-FMT-12.3.6.1, FMT-12.3.7.2, 2002-GR-14.8.1.3-18, 2014-GR-14.9.1.3-18,
*>    GR-14.9.1.4-18]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-fmt-cursor-and-crt-status-without-is.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.6.1, the CURSOR clause and the CRT STATUS clause of the SPECIAL-NAMES paragraph, each without the
*> optional word IS. Both clauses act: the cursor locator holds 002001, line 2 and column 1 (§2002:9.2.5), the
*> start of the second input field, so the cursor starts there (§2002:14.8.1.3 GR18 b) and the key X goes to the
*> second data item; the first keeps its spaces. The enter key is a normal termination, CRT status 0000
*> (§2002:9.2.3). A compiler that lacks a form does not translate the program; one that does not read the cursor
*> locator puts X in the first item, and one that does not set the CRT status leaves the question marks.
*> The later texts have the same clauses: §2014:12.3.6.1, §2023:12.3.7.2; §2014:14.9.1.3 GR18, §2023:14.9.1.4 GR18.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFMSPN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR WS-CUR
    CRT STATUS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 002001.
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
    STRING "CRT STATUS=" WS-CRT "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
