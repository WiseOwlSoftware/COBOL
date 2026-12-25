*>--- conformance-case
*> id: scr-legal-crt-status-item-of-each-section
*> rules: [2002-SR-12.2.6.2-26, 2014-SR-12.3.6.2-30, SR-12.3.7.3-30]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-crt-status-item-of-each-section.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.6.2 SR26: "Data-name-2 shall be described in the working-storage or local-storage section as an
*> alphanumeric data item 4 characters in length." The legal side: the program SLGCRM names an alphanumeric item of
*> four characters of its working-storage section in its CRT STATUS clause, and the program SLGCRS, which it calls,
*> one of its local-storage section.
*> Each program executes two ACCEPT statements and shows the item after each. The first is ended by the enter key, a
*> normal termination: §2002:9.2.3: "CRT status = 0000. The input statement was successfully executed." The second
*> names a record whose one input item is on line 999, which no terminal has: §2002:9.2.3: "CRT status = 8000. The
*> ACCEPT screen statement was unsuccessful because no input screen item was located at a valid screen position." A
*> compiler that refuses the item of one of the sections does not translate the program, and one that does not write
*> the CRT status to it leaves the question marks.
*> The later texts have the same rule: §2014:12.3.6.2 SR30, §2023:12.3.7.3 SR30. The CURSOR clause is not written
*> here, because the format of 2002 prints the two clauses in one sequence and the later formats in the other.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGCRM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-A PIC X(2) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(2) USING WS-A.
01  S2.
    05  LINE 999 COLUMN 1 PIC X(2) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "WORKING-STORAGE ITEM, ENTER KEY=" WS-CRT "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    CALL "SLGCRS"
    MOVE "????" TO WS-CRT
    ACCEPT S2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "WORKING-STORAGE ITEM, LINE 999=" WS-CRT "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
END PROGRAM SLGCRM.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGCRS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS LS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(2) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
LOCAL-STORAGE SECTION.
01  LS-CRT PIC X(4) VALUE "????".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(2) USING WS-A.
01  S2.
    05  LINE 999 COLUMN 1 PIC X(2) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "LOCAL-STORAGE ITEM, ENTER KEY=" LS-CRT "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE "????" TO LS-CRT
    ACCEPT S2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "LOCAL-STORAGE ITEM, LINE 999=" LS-CRT "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    GOBACK.
END PROGRAM SLGCRS.
