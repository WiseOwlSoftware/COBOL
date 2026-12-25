*>--- conformance-case
*> id: scr-fmt-accept-screen-short-forms
*> rules: [2002-FMT-14.8.1.1, 2014-FMT-14.9.1.1, FMT-14.9.1.2]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-fmt-accept-screen-short-forms.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.1.1, format 3 of the ACCEPT statement, in the forms that leave something out. The first statement
*> writes LINE and COLUMN without the optional word AT and both exception phrases without the optional word ON;
*> the second writes COLUMN before LINE and the ON EXCEPTION phrase alone; the third LINE alone and the NOT ON
*> EXCEPTION phrase alone; the fourth no phrase and no END-ACCEPT. The first, third and fourth each take one key
*> and the enter key, a normal termination, after which NOT ON EXCEPTION runs (§2002:14.8.1.3 GR24). The second
*> places its record at line 999, which no terminal has, so its item does not take part (§2002:13.16.33.3 GR14),
*> no input item is at a valid position (§2002:9.2.3, CRT status 8000), the statement is unsuccessful and ON
*> EXCEPTION runs (§2002:14.8.1.3 GR25) without a key being read: the data item keeps KEP and the keys C and D go
*> to the statements that follow. A compiler that lacks a form does not translate the program; one that runs the
*> wrong phrase, or waits for a key in the second statement, prints other values.
*> The later texts have the same format: §2014:14.9.1.1, §2023:14.9.1.2.
*> The standard input holds the keys of the operator; a line end is the enter key.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SFMACC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  F1 PIC X(2) VALUE "??".
01  F2 PIC X(3) VALUE "KEP".
01  F3 PIC X(2) VALUE "??".
01  F4 PIC X(2) VALUE "??".
01  R1 PIC X VALUE "?".
01  R2 PIC X VALUE "?".
01  R3 PIC X VALUE "?".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(2) TO F1.
01  S2.
    05  LINE 1 COLUMN 1 PIC X(3) TO F2.
01  S3.
    05  LINE 1 COLUMN 1 PIC X(2) TO F3.
01  S4.
    05  LINE 1 COLUMN 1 PIC X(2) TO F4.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 LINE 1 COLUMN 1
        EXCEPTION MOVE "E" TO R1
        NOT EXCEPTION MOVE "N" TO R1
    END-ACCEPT
    ACCEPT S2 AT COLUMN 1 LINE 999
        ON EXCEPTION MOVE "E" TO R2
    END-ACCEPT
    ACCEPT S3 AT LINE 1
        NOT ON EXCEPTION MOVE "N" TO R3
    END-ACCEPT
    ACCEPT S4.
    MOVE SPACES TO RESULT-LINE
    STRING "WITHOUT AT AND ON=" F1 "/" R1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN FIRST, ON EXCEPTION ALONE=" F2 "/" R2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NOT ON EXCEPTION ALONE=" F3 "/" R3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO PHRASE, NO END-ACCEPT=" F4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
