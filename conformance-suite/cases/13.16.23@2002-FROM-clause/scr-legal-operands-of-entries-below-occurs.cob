*>--- conformance-case
*> id: scr-legal-operands-of-entries-below-occurs
*> rules: [2002-SR-13.16.23.2-3, 2002-SR-13.16.54.2-3, 2002-SR-13.16.59.2-4, 2014-SR-13.18.25.2-3,
*>    2014-SR-13.18.56.2-3, 2014-SR-13.18.61.2-4, SR-13.18.25.3-3, SR-13.18.56.3-3, SR-13.18.61.3-4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-operands-of-entries-below-occurs.in
*> source-format: free
*>---
*> §2002:13.16.23.2 SR3: "If the subject of this entry is subject to an OCCURS clause, identifier-1 shall be
*> specified without the subscripting normally required." §2002:13.16.54.2 SR3 says the same of the TO clause and
*> §2002:13.16.59.2 SR4 of the USING clause. The legal side, twice.
*> S1 and S3: the entries with the clauses have no OCCURS clause of their own and are subordinate to a group entry
*> with OCCURS 2 TIMES; each names the element of a table of two without a subscript. Corresponding elements are
*> transferred (§2002:13.16.36.3 GR5). S1 has FROM and TO in one item and gets the enter key alone, so PQ, the
*> content of the table of the FROM clause, comes to that of the TO clause (§2002:14.8.1.3 GR13, GR22). In S3 the
*> keys ABCD go to the TO item and the USING item of the first occurrence and then to those of the second: AC and BD.
*> S2: its entries are subject to no OCCURS clause, so each names one element of a table with its subscript. X goes
*> to the second element of the table of the TO clause, Y to the first of that of the USING clause, and the item with
*> FROM and TO gives Q, the second element.
*> A compiler that asks for a subscript in S1 or S3, or refuses one in S2, does not translate the program.
*> The later texts have the same rules: §2014:13.18.25.2 SR3, §2014:13.18.56.2 SR3, §2014:13.18.61.2 SR4;
*> §2023:13.18.25.3 SR3, §2023:13.18.56.3 SR3, §2023:13.18.61.3 SR4.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBY009.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  T-F.
    05  E-F PIC X OCCURS 2 TIMES.
01  T-G.
    05  E-G PIC X OCCURS 2 TIMES.
01  T-T.
    05  E-T PIC X OCCURS 2 TIMES.
01  T-U.
    05  E-U PIC X OCCURS 2 TIMES.
01  T-V.
    05  E-V PIC X OCCURS 2 TIMES.
01  T-W.
    05  E-W PIC X OCCURS 2 TIMES.
01  WS-G PIC X VALUE "?".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE ">".
    05  OCCURS 2 TIMES LINE PLUS 1.
        10  COLUMN 1 PIC X FROM E-F TO E-G.
01  S2.
    05  LINE 1 COLUMN 1 PIC X TO E-V (2) AUTO.
    05  LINE 2 COLUMN 1 PIC X USING E-W (1).
    05  LINE 3 COLUMN 1 PIC X FROM E-F (2) TO WS-G.
01  S3 AUTO.
    05  LINE 1 COLUMN 1 VALUE ">".
    05  OCCURS 2 TIMES LINE PLUS 1.
        10  COLUMN 1 PIC X TO E-T.
        10  COLUMN 3 PIC X USING E-U.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "PQ" TO T-F
    MOVE "??" TO T-G
    MOVE "??" TO T-T
    MOVE SPACES TO T-U
    MOVE "--" TO T-V
    MOVE " -" TO T-W
    ACCEPT S1 END-ACCEPT
    ACCEPT S2 END-ACCEPT
    ACCEPT S3 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "BELOW OCCURS, FROM AND TO=" T-G "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "BELOW OCCURS, TO=" T-T "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "BELOW OCCURS, USING=" T-U "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "TO THE SECOND ELEMENT=" T-V "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "USING THE FIRST ELEMENT=" T-W "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FROM THE SECOND ELEMENT=" WS-G "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
