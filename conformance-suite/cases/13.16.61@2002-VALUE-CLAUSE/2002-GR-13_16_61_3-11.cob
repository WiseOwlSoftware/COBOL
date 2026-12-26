*>--- conformance-case
*> id: 2002-GR-13_16_61_3-11
*> rules: [2002-GR-13.16.61.3-11, 2014-GR-13.18.63.3-11, GR-13.18.63.4-10]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:13.16.61.3 GR11: "If a VALUE clause is specified for a screen item, literal-1 specifies the value of the
*> screen item that is displayed on the screen when directly or indirectly referenced by an ACCEPT screen statement or
*> a DISPLAY screen statement." The literal has three characters from column 1. A second item is put beside the first
*> or on it. §2002:14.8.10.3 GR12: "If two or more of these elementary screen items overlap, the
*> EC-SCREEN-FIELD-OVERLAP exception condition is set to exist." The DISPLAY is then unsuccessful (GR18) and executes
*> its ON EXCEPTION phrase, so the result tells which positions the item takes. Column 3 is taken and column 4 is free.
*> A compiler that does not display the VALUE item, or gives it another size than that of the literal, prints another
*> line. The characters themselves are seen on the terminal only.
*> Referenced directly: DISPLAY F1 names the VALUE item itself, with its line number in WS-L. On line 0 the item cannot
*> be displayed and the DISPLAY is unsuccessful (§2002:13.16.33.3 GR14); on line 1 it is successful. A compiler that
*> finds nothing to display in an item with a VALUE clause alone prints OK for line 0.
*> The later texts have the same rule: §2014:13.18.63.3 GR11, §2023:13.18.63.4 GR10.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. VALEXT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
01  WS-L PIC 9 VALUE 0.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "ABC".
    05  LINE 1 COLUMN 3 VALUE " ".
01  S2.
    05  LINE 1 COLUMN 1 VALUE "ABC".
    05  LINE 1 COLUMN 4 VALUE " ".
01  S3.
    05  LINE 1 COLUMN 1 VALUE "T".
    05  F1 LINE WS-L COLUMN 1 VALUE "ABC".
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
    DISPLAY F1
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    MOVE 1 TO WS-L
    DISPLAY F1
        ON EXCEPTION MOVE "EXC" TO R4
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "3 CHARACTERS AND 3 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "3 CHARACTERS AND 4 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THE ITEM ITSELF, LINE 0 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THE ITEM ITSELF, LINE 1 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
