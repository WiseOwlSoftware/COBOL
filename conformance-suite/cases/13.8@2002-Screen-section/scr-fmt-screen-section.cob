*>--- conformance-case
*> id: scr-fmt-screen-section
*> rules: [2002-FMT-13.8.1, 2014-FMT-13.9.1, FMT-13.9.2, 2002-FMT-13.1.1, 2014-FMT-13.2.1, FMT-13.2.1, DOC-A.4.2-8,
*>     2014-DOC-A.4.1-8, DOC-A.4.2-22, 2014-DOC-A.4.1-22, 2002-DOC-B.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-fmt-screen-section.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.8.1, the general format of the screen section: the header, then constant entries and screen description
*> entries in any number and order, none included. The program's section holds a constant entry, a screen record,
*> a second constant entry and a second screen record; the contained program's section holds no entry. Each
*> ACCEPT takes one key and the enter key into a record of its own, the constants are added, and the contained
*> program answers through its parameter. A compiler that lacks a form does not translate the program.
*> The later texts have the same format: §2014:13.9.1, §2023:13.9.2.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFMSEC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(2) VALUE SPACES.
01  WS-B PIC X(2) VALUE SPACES.
01  WS-SUM PIC 9 VALUE 0.
01  WS-E PIC X VALUE "?".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  K-ONE CONSTANT AS 1.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(2) USING WS-A.
01  K-TWO CONSTANT AS 2.
01  S2.
    05  LINE 1 COLUMN 1 PIC X(2) USING WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    ACCEPT S2 END-ACCEPT
    COMPUTE WS-SUM = K-ONE + K-TWO
    CALL "SFMSEC2" USING WS-E
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST RECORD=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND RECORD=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CONSTANTS=" WS-SUM "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "EMPTY SECTION=" WS-E "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFMSEC2.
DATA DIVISION.
LINKAGE SECTION.
01  LS-E PIC X.
SCREEN SECTION.
PROCEDURE DIVISION USING LS-E.
SUB-PARA.
    MOVE "E" TO LS-E
    GOBACK.
END PROGRAM SFMSEC2.
END PROGRAM SFMSEC.
