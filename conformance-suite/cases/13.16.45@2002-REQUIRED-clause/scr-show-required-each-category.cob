*>--- conformance-case
*> id: scr-show-required-each-category
*> rules: [2002-GR-13.16.45.2-3, 2014-GR-13.18.47.2-3, GR-13.18.47.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-required-each-category.in
*> source-format: free
*>---
*> §2002:13.16.45.2 GR3: "The effect of the REQUIRED clause is to reject the terminator keystroke and any other
*> cursor-moving keystrokes that would cause the cursor to move to another screen item unless the required termination
*> condition is satisfied." The test 2002-GR-13_16_45_2-3 shows an alphanumeric item; this one shows the other
*> categories of the rule. The condition is satisfied "if a screen item is alphanumeric or alphanumeric-edited and
*> contains at least one non-space character", "if a screen item is national or national-edited and contains at least
*> one non-space character", "if a screen item is numeric or numeric-edited and contains a non-zero value" and "if a
*> screen item is boolean and contains a non-zero value".
*> Each ACCEPT statement names one item with REQUIRED, and the operator's first key is the enter key. Each category has
*> two items. The initial value of the first satisfies the condition, though a part of the item is spaces or zeros, and
*> the enter key ends the ACCEPT. The initial value of the second, spaces or zero, does not: the key is rejected, three
*> keys fill the item from its first position to its last, whether a key replaces a character or is put before it, and
*> the second enter key ends the ACCEPT.
*> A compiler that takes the enter key in an item of zeros or spaces leaves it as it was; one that asks for more than
*> one non-space character, or for keyed data, gives an item the keys of another line. Each such fault moves every
*> later line of the input by one, down to the last ACCEPT, which gets END.
*> The later texts have the same rule: §2014:13.18.47.2 GR3, §2023:13.18.47.3 GR3. The standard input holds the keys of
*> the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPREQC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  SRC-1 PIC X(2) VALUE " C".
01  SRC-0 PIC X(2) VALUE SPACES.
01  E1 PIC X(3) VALUE "???".
01  E0 PIC X(3) VALUE "???".
01  N1 PIC N(3) VALUE N" C ".
01  N0 PIC N(3) VALUE N"   ".
01  NAT-1 PIC N(2) VALUE N" C".
01  NAT-0 PIC N(2) VALUE N"  ".
01  M1 PIC N(3) VALUE N"???".
01  M0 PIC N(3) VALUE N"???".
01  U1 PIC 9(3) VALUE 5.
01  U0 PIC 9(3) VALUE 0.
01  V1 PIC 9(3) VALUE 5.
01  V0 PIC 9(3) VALUE 0.
01  B1 PIC 1(3) VALUE B"010".
01  B0 PIC 1(3) VALUE B"000".
01  WS-END PIC X(3) VALUE "???".
01  FLAGS.
    05  C1 PIC X(5) VALUE "NONE".
    05  C2 PIC X(5) VALUE "NONE".
    05  C3 PIC X(5) VALUE "NONE".
    05  C4 PIC X(5) VALUE "NONE".
    05  C5 PIC X(5) VALUE "NONE".
    05  C6 PIC X(5) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S01.
    05  LINE 1 COLUMN 1 PIC XBX FROM SRC-1 TO E1 REQUIRED.
01  S02.
    05  LINE 1 COLUMN 1 PIC XBX FROM SRC-0 TO E0 REQUIRED.
01  S03.
    05  LINE 1 COLUMN 1 PIC N(3) USING N1 REQUIRED.
01  S04.
    05  LINE 1 COLUMN 1 PIC N(3) USING N0 REQUIRED.
01  S05.
    05  LINE 1 COLUMN 1 PIC NBN FROM NAT-1 TO M1 REQUIRED.
01  S06.
    05  LINE 1 COLUMN 1 PIC NBN FROM NAT-0 TO M0 REQUIRED.
01  S07.
    05  LINE 1 COLUMN 1 PIC 9(3) USING U1 REQUIRED.
01  S08.
    05  LINE 1 COLUMN 1 PIC 9(3) USING U0 REQUIRED.
01  S09.
    05  LINE 1 COLUMN 1 PIC ZZ9 USING V1 REQUIRED.
01  S10.
    05  LINE 1 COLUMN 1 PIC ZZ9 USING V0 REQUIRED.
01  S11.
    05  LINE 1 COLUMN 1 PIC 1(3) USING B1 REQUIRED.
01  S12.
    05  LINE 1 COLUMN 1 PIC 1(3) USING B0 REQUIRED.
01  S13.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-END.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S01 END-ACCEPT
    ACCEPT S02 END-ACCEPT
    ACCEPT S03 END-ACCEPT
    ACCEPT S04 END-ACCEPT
    ACCEPT S05 END-ACCEPT
    ACCEPT S06 END-ACCEPT
    ACCEPT S07 END-ACCEPT
    ACCEPT S08 END-ACCEPT
    ACCEPT S09 END-ACCEPT
    ACCEPT S10 END-ACCEPT
    ACCEPT S11 END-ACCEPT
    ACCEPT S12 END-ACCEPT
    ACCEPT S13 END-ACCEPT
    IF N1 = N" C "
        MOVE "SAME" TO C1
    ELSE
        MOVE "OTHER" TO C1
    END-IF
    IF N0 = N"XYZ"
        MOVE "SAME" TO C2
    ELSE
        MOVE "OTHER" TO C2
    END-IF
    IF M1 = N"  C"
        MOVE "SAME" TO C3
    ELSE
        MOVE "OTHER" TO C3
    END-IF
    IF M0 = N"X Y"
        MOVE "SAME" TO C4
    ELSE
        MOVE "OTHER" TO C4
    END-IF
    IF B1 = B"010"
        MOVE "SAME" TO C5
    ELSE
        MOVE "OTHER" TO C5
    END-IF
    IF B0 = B"001"
        MOVE "SAME" TO C6
    ELSE
        MOVE "OTHER" TO C6
    END-IF
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC-EDITED, ONE CHARACTER=" E1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC-EDITED, SPACES, THEN KEYED=" E0 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL, ONE CHARACTER " C1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL, SPACES, THEN KEYED XYZ " C2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL-EDITED, ONE CHARACTER " C3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL-EDITED, SPACES, THEN KEYED X Y " C4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC, 5=" U1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC, ZERO, THEN KEYED=" U0 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC-EDITED, 5=" V1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC-EDITED, ZERO, THEN KEYED=" V0 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "BOOLEAN IS 010 " C5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "BOOLEAN, ZERO, THEN KEYED 001 " C6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LAST ACCEPT=" WS-END DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
