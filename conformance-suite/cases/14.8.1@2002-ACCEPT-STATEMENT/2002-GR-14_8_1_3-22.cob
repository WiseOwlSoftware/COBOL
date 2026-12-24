*>--- conformance-case
*> id: 2002-GR-14_8_1_3-22
*> rules: [2002-GR-14.8.1.3-22, 2014-GR-14.9.1.3-22, GR-14.9.1.4-22]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-14_8_1_3-22.in
*> source-format: free
*>---
*> §2002:14.8.1.3 GR22: "The ACCEPT screen statement causes the transfer of data from each elementary screen item
*> that is subordinate to screen-name-1 and is specified with the TO or USING clause to the data item referenced in
*> the TO or USING clause." GR22a: a numeric item is transferred by COMPUTE with FUNCTION NUMVAL, so the 042 of the
*> screen item, its initial value from the FROM item, gives 42 in a field with four integer digits and one decimal
*> place, where the characters 042 would be 420. GR22c: another one by MOVE, so ABC is followed by spaces in a field
*> of 5 characters, and DEF loses its last character in one of 2. The keys fill the two alphanumeric items, which
*> start as spaces, and the enter key leaves the numeric one as it is. A compiler that leaves a field out, or copies
*> the characters into the numeric one, shows other values. The standard input holds the keys of the operator; a line
*> end is the enter key.
*> The later texts have the same rule: §2014:14.9.1.3 GR22, §2023:14.9.1.4 GR22.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACCXFER.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-L PIC X(5) VALUE SPACES.
01  WS-S PIC X(2) VALUE "??".
01  WS-T PIC X(3) VALUE SPACES.
01  WS-F PIC 9(3) VALUE 42.
01  WS-N PIC 9(4)V9 VALUE 7.
01  WS-NE PIC ZZZ9.9.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1 AUTO.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-L.
    05  LINE 2 COLUMN 1 PIC X(3) FROM WS-T TO WS-S.
    05  LINE 3 COLUMN 1 PIC 9(3) FROM WS-F TO WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE WS-N TO WS-NE
    MOVE SPACES TO RESULT-LINE
    STRING "LONGER FIELD=" WS-L "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "SHORTER FIELD=" WS-S "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC FIELD=" WS-NE DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
