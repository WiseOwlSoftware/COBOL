*>--- conformance-case
*> id: scr-legal-value-literal-of-the-usage
*> rules: [2002-SR-13.16.61.2-13, 2014-SR-13.18.63.2-14, SR-13.18.63.3-15]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-legal-value-literal-of-the-usage.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.61.2 SR13: "In the screen section, literal-1 shall be an alphanumeric literal if usage display is
*> specified or a national literal if usage national is specified. Literal-1 shall not be a figurative constant." The
*> legal side: an alphanumeric literal in an entry with no USAGE clause, which is of usage display (S1), in an entry
*> with USAGE DISPLAY (S2) and in an entry of a group with USAGE DISPLAY (S3); a national literal in an entry with
*> USAGE NATIONAL (S4) and in an entry of a group with USAGE NATIONAL (S5). No literal is a figurative constant.
*> §2002:14.8.10.3 GR12: "If two or more of these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP
*> exception condition is set to exist." The checking is on, so a DISPLAY with an overlap executes ON EXCEPTION.
*> Each of the five records has a second output item of one character on a column its literal takes, column 2 of the
*> two characters of an alphanumeric literal and column 1 of a national literal, so each DISPLAY executes ON
*> EXCEPTION. S6 and S7 have the second item on line 2 and execute NOT ON EXCEPTION, so the exceptions of the first
*> five come from the literals. A compiler that refuses a form does not translate the program, and one that drops an
*> entry with one of the forms prints OK for it.
*> The later texts have the same rule: §2014:13.18.63.2 SR14, §2023:13.18.63.3 SR15.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGVLU.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
    05  R5 PIC X(4) VALUE "NONE".
    05  R6 PIC X(4) VALUE "NONE".
    05  R7 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "AB".
    05  LINE 1 COLUMN 2 VALUE "*".
01  S2.
    05  LINE 1 COLUMN 1 VALUE "AB" USAGE DISPLAY.
    05  LINE 1 COLUMN 2 VALUE "*".
01  S3.
    05  USAGE DISPLAY.
        10  LINE 1 COLUMN 1 VALUE "AB".
    05  LINE 1 COLUMN 2 VALUE "*".
01  S4.
    05  LINE 1 COLUMN 1 VALUE N"AB" USAGE NATIONAL.
    05  LINE 1 COLUMN 1 VALUE "*".
01  S5.
    05  USAGE NATIONAL.
        10  LINE 1 COLUMN 1 VALUE N"AB".
    05  LINE 1 COLUMN 1 VALUE "*".
01  S6.
    05  LINE 1 COLUMN 1 VALUE "AB".
    05  LINE 2 COLUMN 2 VALUE "*".
01  S7.
    05  LINE 1 COLUMN 1 VALUE N"AB" USAGE NATIONAL.
    05  LINE 2 COLUMN 1 VALUE "*".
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
    DISPLAY S5
        ON EXCEPTION MOVE "EXC" TO R5
        NOT ON EXCEPTION MOVE "OK" TO R5
    END-DISPLAY
    DISPLAY S6
        ON EXCEPTION MOVE "EXC" TO R6
        NOT ON EXCEPTION MOVE "OK" TO R6
    END-DISPLAY
    DISPLAY S7
        ON EXCEPTION MOVE "EXC" TO R7
        NOT ON EXCEPTION MOVE "OK" TO R7
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC, NO USAGE CLAUSE=" R1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC, USAGE DISPLAY=" R2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC, USAGE DISPLAY OF THE GROUP=" R3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL, USAGE NATIONAL=" R4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL, USAGE NATIONAL OF THE GROUP=" R5 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC, SECOND ITEM ON LINE 2=" R6 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL, SECOND ITEM ON LINE 2=" R7 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
