*>--- conformance-case
*> id: scr-show-occurs-using-a-table-in-an-accept
*> rules: [2002-GR-13.16.36.3-5, 2014-GR-13.18.38.3-5, GR-13.18.38.4-5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-occurs-using-a-table-in-an-accept.in
*> source-format: free
*>---
*> §2002:13.16.36.3 GR5: "During a DISPLAY screen or an ACCEPT screen statement that references a screen item whose
*> description includes the OCCURS clause and whose description or whose subordinate's description includes a FROM, TO,
*> or USING clause, the data values for corresponding table elements are moved from the data table element to the
*> screen table element or from the screen table element to the data table element." The two tables have USING, so an
*> ACCEPT moves their elements both ways.
*> To the screen table: each occurrence of S1 is one character, shorter than its element of the table TA, which holds
*> GH, IJ and KL. The operator presses the enter key alone. Each occurrence has the first character of its element, "as
*> if the following statement were executed: MOVE screen-item TO receiving-field" (§2002:14.8.1.3 GR22 c) puts it back
*> with a space after it, and TA holds G, I and K, each before a space. A compiler that does not move an element leaves
*> its two characters, and one that moves the first element to every occurrence gives G three times.
*> From the screen table: TB holds spaces, spaces and EF. The keys AB fill the first occurrence of S2, whose AUTO
*> clause moves the cursor to the next (§2002:13.16.3.2 GR4), CD fill the second, and the enter key ends the ACCEPT. TB
*> holds ABCDEF. A compiler that moves one element back alone, or in another order, gives another line.
*> The later texts have the same rule: §2014:13.18.38.3 GR5, §2023:13.18.38.4 GR5. The standard input holds the keys of
*> the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPOCCUS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  TA VALUE "GHIJKL".
    05  TA-E PIC X(2) OCCURS 3 TIMES.
01  TB VALUE "    EF".
    05  TB-E PIC X(2) OCCURS 3 TIMES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "T".
    05  OCCURS 3 TIMES COLUMN PLUS 2 PIC X USING TA-E.
01  S2.
    05  LINE 1 COLUMN 1 VALUE "T".
    05  OCCURS 3 TIMES COLUMN PLUS 2 PIC X(2) USING TB-E AUTO.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    ACCEPT S2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "TABLE TO THE SCREEN AND BACK=" TA "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED TABLE=" TB "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
