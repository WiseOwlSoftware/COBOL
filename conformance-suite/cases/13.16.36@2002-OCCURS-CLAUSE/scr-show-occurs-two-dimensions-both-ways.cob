*>--- conformance-case
*> id: scr-show-occurs-two-dimensions-both-ways
*> rules: [2002-GR-13.16.36.3-5, 2014-GR-13.18.38.3-5, GR-13.18.38.4-5, 2002-SR-8.4.1.2.2-5,
*>    2014-SR-8.4.1.2.2-5, SR-8.4.2.3.3-5, 2002-SR-13.16.23.2-3, 2002-SR-13.16.54.2-3,
*>    2002-SR-13.16.59.2-4, 2014-SR-13.18.25.2-3, 2014-SR-13.18.56.2-3, 2014-SR-13.18.61.2-4,
*>    SR-13.18.25.3-3, SR-13.18.56.3-3, SR-13.18.61.3-4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-occurs-two-dimensions-both-ways.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.36.3 GR5: "the data values for corresponding table elements are moved from the data table element to the
*> screen table element or from the screen table element to the data table element." The screen table of S1 has two
*> dimensions of two occurrences; each element has FROM an element of the table TA and TO an element of the table TB,
*> and the AUTO clause.
*> TA holds spaces in its first row and CD in its second, so the ACCEPT gives the screen elements of the first row
*> spaces and those of the second C and D as initial values (§2002:14.8.1.3 GR13). The cursor starts in the first input
*> field, the element (1, 1); "The order of fields is determined by the order of declaration of screen items in a
*> screen description entry" (§2002:9.2.1), so the next field is the element (1, 2) of the same occurrence of the outer
*> entry. The key W fills the element (1, 1), the AUTO clause moves the cursor on (§2002:13.16.3.2 GR4), the key X
*> fills the element (1, 2), and the enter key ends the ACCEPT. Each screen element gives its value to its element of
*> TB (§2002:14.8.1.3 GR22), so TB holds WXCD.
*> A compiler that moves one element to every occurrence gives WXDD or WX and two spaces. One that takes the dimensions
*> the other way round in both directions shows C in the screen element (1, 2) and gives the key X to the element (2,
*> 1) of TB and a space to the element (1, 2); one that does so in one direction alone gives W, X, a space and D. One
*> that transfers one way alone leaves ???? or gives spaces for C and D. Each occurrence of the outer entry is on a
*> line of its own (LINE PLUS 1) and the two elements of it stand apart on that line (COLUMN PLUS 2), so no two
*> elements overlap.
*> §2002:8.4.1.2.2 SR5: "Each table element reference shall be subscripted except when such reference appears:" e) "In
*> the FROM, TO, or USING clause of a screen description entry when the subject of the entry has an OCCURS clause." The
*> three clauses name table elements with no subscript: FROM and TO in S1, USING in S2, whose ACCEPT, ended by the
*> enter key, leaves the table TC as it was. A compiler that asks for a subscript there does not translate the program.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rules: §2014:13.18.38.3 GR5, §2023:13.18.38.4 GR5, §2014:8.4.1.2.2 SR5 e),
*> §2023:8.4.2.3.3 SR5 f), §2014:9.2.1, §2023:9.2.1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWOCC2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  TA.
    05  TA-R OCCURS 2 TIMES.
        10  TA-E PIC X OCCURS 2 TIMES.
01  TB.
    05  TB-R OCCURS 2 TIMES.
        10  TB-E PIC X OCCURS 2 TIMES.
01  TC.
    05  TC-E PIC X OCCURS 2 TIMES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "T".
    05  OCCURS 2 TIMES LINE PLUS 1.
        10  OCCURS 2 TIMES COLUMN PLUS 2 PIC X FROM TA-E TO TB-E AUTO.
01  S2.
    05  LINE 1 COLUMN 1 VALUE "T".
    05  OCCURS 2 TIMES COLUMN PLUS 2 PIC X USING TC-E.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "  CD" TO TA
    MOVE "????" TO TB
    MOVE "XY" TO TC
    ACCEPT S1 END-ACCEPT
    ACCEPT S2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "TABLE OF THE TO CLAUSE=" TB "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "TABLE OF THE USING CLAUSE=" TC "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
