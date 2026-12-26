*>--- conformance-case
*> id: scr-show-display-at-a-position
*> rules: [2002-GR-14.8.10.3-13, 2014-GR-14.9.10.3-14, GR-14.9.11.4-14, 2002-GR-14.8.10.3-14, 2014-GR-14.9.10.3-15,
*>    GR-14.9.11.4-15, 2002-GR-14.8.10.3-15, 2014-GR-14.9.10.3-16, GR-14.9.11.4-16]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:14.8.10.3 GR13: "The LINE and COLUMN phrases give the position on the terminal display screen at which the
*> screen record associated with screen-name-1 is to start. The position is relative to the leftmost character column
*> in the topmost line of the display that is identified as column 1 of line 1. Each subordinate elementary screen item
*> is located relative to the start of the containing screen record. Identifier-2 and identifier-3 are evaluated once
*> at the start of execution of the statement." §2002:14.8.10.3 GR14: "If the LINE phrase is not specified, the screen
*> record starts on line 1." §2002:14.8.10.3 GR15: "If the COLUMN phrase is not specified, the screen record starts in
*> column 1."
*> The program shows the positions by the last line and the last column of the terminal. An item beyond either makes
*> the DISPLAY unsuccessful (§2002:13.16.33.3 GR14, §2002:13.16.14.3 GR19, §2002:14.8.10.3 GR18), so the ON EXCEPTION
*> phrase tells whether an item is on the screen. The item of one character at line 1, column 1 of S1 is displayed AT
*> LINE 1, 2, 3 and so on until the phrase is executed: the number before is that of the last line, WS-LAST. In the
*> same way WS-WIDE becomes that of the last column. The terminal has 4 lines and 6 columns or more.
*> The origin: S1 AT LINE 1 COLUMN 1 is displayed, and AT LINE 0 is not, since the topmost line is line 1. AT LINE 1
*> COLUMN 0 is not either, since the leftmost column is column 1: "If a column number of zero is specified, the
*> EC-SCREEN-STARTING-COLUMN exception condition is set to exist" (§2002:13.16.14.3 GR18). A compiler that counts the
*> lines or the columns from 0 prints OK there.
*> The items: the item on line 3 of its record is on the last line when the record starts two lines above it, and
*> beyond it when the record starts one line above. The item in column 5 of its record is in the last column when the
*> record starts four columns before it, and beyond it when it starts three columns before. Each of the two is the
*> second item of its record, behind one at line 1, column 1, so a compiler that moves the first item of a record alone
*> prints OK beyond the last line and the last column.
*> No phrase: an item whose line number is WS-LAST is on the screen, and one with the next number is not, so the record
*> starts on line 1. A record that starts one line higher has room for both, and one that starts on line 2 or later for
*> neither. The same with the column. The statement directly before has AT LINE 2, or AT COLUMN 2, so a compiler that
*> keeps the line or the column of the last DISPLAY prints EXC for the last line or the last column.
*> Evaluated once: the operands are elements of a table, and the subscripts are a function that counts its activations.
*> The first element is 1, the others 99999, which no terminal has. The statement is successful, and the next
*> activation after it returns 2 for each phrase.
*> A compiler that ignores a phrase, counts from 0, places every item at the start of the record, starts the record at
*> the end of the last DISPLAY or evaluates an operand twice prints another line.
*> The later texts have the same rules: §2014:14.9.10.3 GR14 to GR16, §2023:14.9.11.4 GR14 to GR16.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
FUNCTION-ID. SRPNEXTD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CALLS VALUE "00".
    05  TIMES-CALLED PIC 9 OCCURS 2 TIMES.
LINKAGE SECTION.
01  WHICH PIC 9.
01  RES PIC 9.
PROCEDURE DIVISION USING WHICH RETURNING RES.
    ADD 1 TO TIMES-CALLED (WHICH)
    MOVE TIMES-CALLED (WHICH) TO RES
    GOBACK.
END FUNCTION SRPNEXTD.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPDSPAT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION SRPNEXTD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-LAST PIC 9(5) VALUE 0.
01  WS-WIDE PIC 9(5) VALUE 0.
01  WS-N PIC 9(5) VALUE 0.
01  WS-END PIC X VALUE "N".
01  WS-ONE PIC 9 VALUE 1.
01  WS-TWO PIC 9 VALUE 2.
01  POSITION-VALUES VALUE "000019999999999".
    05  T-POS PIC 9(5) OCCURS 3 TIMES.
01  NEXT-1 PIC 9 VALUE 0.
01  NEXT-2 PIC 9 VALUE 0.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
    05  R5 PIC X(4) VALUE "NONE".
    05  R6 PIC X(4) VALUE "NONE".
    05  R7 PIC X(4) VALUE "NONE".
    05  R8 PIC X(4) VALUE "NONE".
    05  R9 PIC X(4) VALUE "NONE".
    05  R10 PIC X(4) VALUE "NONE".
    05  R11 PIC X(4) VALUE "NONE".
    05  R12 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE " ".
01  S2.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  LINE 3 COLUMN 1 VALUE " ".
01  S3.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  LINE 1 COLUMN 5 VALUE " ".
01  S4.
    05  LINE WS-N COLUMN 1 VALUE " ".
01  S5.
    05  LINE 1 COLUMN WS-N VALUE " ".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1 AT LINE 1 COLUMN 1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY S1 AT LINE WS-N COLUMN 1
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY S1 AT LINE 1 COLUMN WS-N
        ON EXCEPTION MOVE "EXC" TO R12
        NOT ON EXCEPTION MOVE "OK" TO R12
    END-DISPLAY
    PERFORM UNTIL WS-END = "Y" OR WS-LAST = 9999
        ADD 1 TO WS-LAST
        DISPLAY S1 AT LINE WS-LAST COLUMN 1
            ON EXCEPTION MOVE "Y" TO WS-END
        END-DISPLAY
    END-PERFORM
    SUBTRACT 1 FROM WS-LAST
    MOVE "N" TO WS-END
    PERFORM UNTIL WS-END = "Y" OR WS-WIDE = 9999
        ADD 1 TO WS-WIDE
        DISPLAY S1 AT LINE 1 COLUMN WS-WIDE
            ON EXCEPTION MOVE "Y" TO WS-END
        END-DISPLAY
    END-PERFORM
    SUBTRACT 1 FROM WS-WIDE
    COMPUTE WS-N = WS-LAST - 2
    DISPLAY S2 AT LINE WS-N COLUMN 1
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    COMPUTE WS-N = WS-LAST - 1
    DISPLAY S2 AT LINE WS-N COLUMN 1
        ON EXCEPTION MOVE "EXC" TO R4
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-DISPLAY
    COMPUTE WS-N = WS-WIDE - 4
    DISPLAY S3 AT LINE 1 COLUMN WS-N
        ON EXCEPTION MOVE "EXC" TO R5
        NOT ON EXCEPTION MOVE "OK" TO R5
    END-DISPLAY
    COMPUTE WS-N = WS-WIDE - 3
    DISPLAY S3 AT LINE 1 COLUMN WS-N
        ON EXCEPTION MOVE "EXC" TO R6
        NOT ON EXCEPTION MOVE "OK" TO R6
    END-DISPLAY
    MOVE WS-LAST TO WS-N
    DISPLAY S1 AT LINE 2 COLUMN 1 END-DISPLAY
    DISPLAY S4 AT COLUMN 1
        ON EXCEPTION MOVE "EXC" TO R7
        NOT ON EXCEPTION MOVE "OK" TO R7
    END-DISPLAY
    ADD 1 TO WS-N
    DISPLAY S1 AT LINE 2 COLUMN 1 END-DISPLAY
    DISPLAY S4 AT COLUMN 1
        ON EXCEPTION MOVE "EXC" TO R8
        NOT ON EXCEPTION MOVE "OK" TO R8
    END-DISPLAY
    MOVE WS-WIDE TO WS-N
    DISPLAY S1 AT LINE 1 COLUMN 2 END-DISPLAY
    DISPLAY S5 AT LINE 1
        ON EXCEPTION MOVE "EXC" TO R9
        NOT ON EXCEPTION MOVE "OK" TO R9
    END-DISPLAY
    ADD 1 TO WS-N
    DISPLAY S1 AT LINE 1 COLUMN 2 END-DISPLAY
    DISPLAY S5 AT LINE 1
        ON EXCEPTION MOVE "EXC" TO R10
        NOT ON EXCEPTION MOVE "OK" TO R10
    END-DISPLAY
    DISPLAY S1
        AT LINE T-POS (FUNCTION SRPNEXTD (WS-ONE))
        COLUMN T-POS (FUNCTION SRPNEXTD (WS-TWO))
        ON EXCEPTION MOVE "EXC" TO R11
        NOT ON EXCEPTION MOVE "OK" TO R11
    END-DISPLAY
    MOVE FUNCTION SRPNEXTD (WS-ONE) TO NEXT-1
    MOVE FUNCTION SRPNEXTD (WS-TWO) TO NEXT-2
    MOVE SPACES TO RESULT-LINE
    STRING "AT 1, 1 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "AT LINE 0 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "AT COLUMN 0 " R12 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 3 OF THE RECORD ON THE LAST LINE " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 3 OF THE RECORD BEYOND IT " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN 5 OF THE RECORD IN THE LAST COLUMN " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN 5 OF THE RECORD BEYOND IT " R6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO LINE PHRASE, THE LAST LINE " R7 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO LINE PHRASE, BEYOND IT " R8 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO COLUMN PHRASE, THE LAST COLUMN " R9 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO COLUMN PHRASE, BEYOND IT " R10 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "POSITION FROM A TABLE " R11 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT ACTIVATIONS=" NEXT-1 NEXT-2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
END PROGRAM SRPDSPAT.
