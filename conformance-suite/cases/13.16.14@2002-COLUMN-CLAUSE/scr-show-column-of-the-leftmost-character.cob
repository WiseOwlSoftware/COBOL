*>--- conformance-case
*> id: scr-show-column-of-the-leftmost-character
*> rules: [2002-GR-13.16.14.3-13, 2014-GR-13.18.14.3-13, GR-13.18.14.4-13, DOC-A.4.2-7, 2014-DOC-A.4.1-7]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.14.3 GR13: "The COLUMN clause specifies the column in which the leftmost character of the screen item is
*> to appear on the screen during the execution of an ACCEPT screen or a DISPLAY screen statement. Positioning of the
*> screen record and within the screen record appears the same on the terminal display regardless of whether the whole
*> screen record or just a portion of it is referenced in an ACCEPT screen or a DISPLAY screen statement."
*> The columns an item takes are shown by a second output item of one character beside it or on it: §2002:14.8.10.3
*> GR12: "If two or more of these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is
*> set to exist." The checking is on, so a DISPLAY with an overlap executes ON EXCEPTION. An item of three characters
*> with COLUMN 5 takes columns 5 to 7: the second item in column 4 or 8 is beside it, in column 5 or 7 on it. A
*> compiler that puts the rightmost character, or the middle one, in the column of the clause fails one of the four.
*> The second sentence: in S5 and S6 the group has an item with COLUMN PLUS 1 after the two characters of the record's
*> first item, so it stands in column 3 also when the DISPLAY names the group alone; the group's other item, in column
*> 3, is on it and, in column 4, beside it. A compiler that places the group as if it were a record of its own puts the
*> first of its items in column 1 or 2 and prints OK twice.
*> The later texts have the same rule: §2014:13.18.14.3 GR13, §2023:13.18.14.4 GR13.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWCOLLM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
    05  R5 PIC X(4) VALUE "NONE".
    05  R6 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 5 VALUE "ABC".
    05  LINE 1 COLUMN 4 VALUE "*".
01  S2.
    05  LINE 1 COLUMN 5 VALUE "ABC".
    05  LINE 1 COLUMN 5 VALUE "*".
01  S3.
    05  LINE 1 COLUMN 5 VALUE "ABC".
    05  LINE 1 COLUMN 7 VALUE "*".
01  S4.
    05  LINE 1 COLUMN 5 VALUE "ABC".
    05  LINE 1 COLUMN 8 VALUE "*".
01  S5.
    05  LINE 1 COLUMN 1 VALUE "AB".
    05  G5.
        10  COLUMN PLUS 1 VALUE "C".
        10  COLUMN 3 VALUE "*".
01  S6.
    05  LINE 1 COLUMN 1 VALUE "AB".
    05  G6.
        10  COLUMN PLUS 1 VALUE "C".
        10  COLUMN 4 VALUE "*".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY S3
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    DISPLAY S4
        ON EXCEPTION MOVE "EXC" TO R4
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-DISPLAY
    DISPLAY G5
        ON EXCEPTION MOVE "EXC" TO R5
        NOT ON EXCEPTION MOVE "OK" TO R5
    END-DISPLAY
    DISPLAY G6
        ON EXCEPTION MOVE "EXC" TO R6
        NOT ON EXCEPTION MOVE "OK" TO R6
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "THREE CHARACTERS AT COLUMN 5, ONE AT 4 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THREE CHARACTERS AT COLUMN 5, ONE AT 5 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THREE CHARACTERS AT COLUMN 5, ONE AT 7 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THREE CHARACTERS AT COLUMN 5, ONE AT 8 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "GROUP ALONE, ITEMS AT COLUMNS 3 AND 3 " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "GROUP ALONE, ITEMS AT COLUMNS 3 AND 4 " R6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
