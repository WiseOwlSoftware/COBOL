*>--- conformance-case
*> id: scr-fmt-display-screen-short-forms
*> rules: [2002-FMT-14.8.10.1, 2014-FMT-14.9.10.1, FMT-14.9.11.2]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.10.1, format 2 of the DISPLAY statement, in the forms that leave something out. The first statement
*> writes LINE and COLUMN without the optional word AT and both exception phrases without the optional word ON;
*> the second LINE alone and the ON EXCEPTION phrase alone, without AT and ON; the third COLUMN alone and the NOT
*> ON EXCEPTION phrase alone; the fourth no phrase and no END-DISPLAY. The first and third are successful, so NOT
*> ON EXCEPTION runs (§2002:14.8.10.3 GR16). The second places its record at line 999, which no terminal has:
*> EC-SCREEN-LINE-NUMBER exists (§2002:13.16.33.3 GR14; its checking is enabled), the statement is unsuccessful
*> (§2002:14.8.10.3 GR18) and ON EXCEPTION runs (GR17). A compiler that lacks a form does not translate the
*> program, and one that runs the wrong phrase prints another letter.
*> The later texts have the same format: §2014:14.9.10.1, §2023:14.9.11.2.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SFMDSP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  R1 PIC X VALUE "?".
01  R2 PIC X VALUE "?".
01  R3 PIC X VALUE "?".
01  R4 PIC X VALUE "?".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "V".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1 LINE 1 COLUMN 1
        EXCEPTION MOVE "E" TO R1
        NOT EXCEPTION MOVE "N" TO R1
    END-DISPLAY
    DISPLAY S1 LINE 999
        EXCEPTION MOVE "E" TO R2
    END-DISPLAY
    DISPLAY S1 AT COLUMN 1
        NOT ON EXCEPTION MOVE "N" TO R3
    END-DISPLAY
    DISPLAY S1.
    MOVE "R" TO R4.
    MOVE SPACES TO RESULT-LINE
    STRING "WITHOUT AT AND ON=" R1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE ALONE, EXCEPTION ALONE=" R2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN ALONE, NOT ON EXCEPTION ALONE=" R3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO PHRASE, NO END-DISPLAY=" R4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
