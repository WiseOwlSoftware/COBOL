*>--- conformance-case
*> id: scr-fmt-set-attribute-word-lists
*> rules: [2002-FMT-14.8.35.1, 2014-FMT-14.9.35.1, FMT-14.9.39.2, SR-8.10-T1.5, 2014-SR-8.10-T1.2, 2002-SR-8.10-T1.2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-fmt-set-attribute-word-lists.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.35.1, format 6 of the SET statement: one or more attribute words, then OFF or ON, and that group
*> one or more times. The first statement writes two words before OFF and two before ON, the second and third one
*> word and one group each; between them the six words and both of OFF and ON are written. The item is then
*> displayed and accepted: its data item holds spaces, the key A goes to the first position and the enter key ends
*> the statement. A compiler that lacks a form does not translate the program, and one in which a SET statement
*> removes the item from the screen leaves the data item as spaces.
*> The later texts have the same format: §2014:14.9.35.1, §2023:14.9.39.2.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFMSET.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(2) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  S-ITEM LINE 1 COLUMN 1 PIC X(2) USING WS-A HIGHLIGHT.
PROCEDURE DIVISION.
MAIN-PARA.
    SET S-ITEM ATTRIBUTE BELL BLINK OFF UNDERLINE REVERSE-VIDEO ON
    SET S-ITEM ATTRIBUTE HIGHLIGHT OFF
    SET S-ITEM ATTRIBUTE LOWLIGHT ON
    DISPLAY S1 END-DISPLAY
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "AFTER SET=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
