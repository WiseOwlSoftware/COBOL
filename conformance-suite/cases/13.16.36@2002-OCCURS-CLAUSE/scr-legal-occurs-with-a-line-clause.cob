*>--- conformance-case
*> id: scr-legal-occurs-with-a-line-clause
*> rules: [2002-SR-13.16.36.2-14, 2014-SR-13.18.38.2-15, SR-13.18.38.3-15, 2002-SR-13.16.36.2-13,
*>    2014-SR-13.18.38.2-14, SR-13.18.38.3-14, 2002-SR-13.16.36.2-12, 2014-SR-13.18.38.2-13, SR-13.18.38.3-13,
*>    2002-GR-13.16.36.3-6, 2014-GR-13.18.38.3-6, GR-13.18.38.4-6]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-occurs-with-a-line-clause.in
*> source-format: free
*>---
*> §2002:13.16.36.2 SR14: "If a screen description entry that includes the OCCURS clause also contains the LINE
*> clause, then the LINE clause shall include the PLUS or MINUS phrase, unless the screen description entry also
*> includes a COLUMN clause with a PLUS or MINUS phrase." The legal side: an entry with OCCURS 2 TIMES and LINE PLUS
*> 1 (S1), with LINE MINUS 1 (S2), with LINE 2 and COLUMN PLUS 2 (S3) and with LINE 2 and COLUMN MINUS 2 (S4).
*> Each occurrence is placed as an entry with the same clause (§2002:13.16.36.3 GR6: "each occurrence behaves as
*> though it had the same LINE clause specified", and the same for COLUMN), after the literal T that is the first
*> item of the record. S1: T is in line 1 column 1, the occurrences are in lines 2 and 3, column 1 (§2002:13.16.14.3
*> GR16). S2: T is in line 5, the occurrences are in lines 4 and 3. S3: the occurrences are in line 2, columns 3 and
*> 5. S4: T is in column 10, the occurrences are in line 2, columns 8 and 6.
*> Before each ACCEPT the cursor locator gets the position of the second occurrence, so the cursor starts in it
*> (§2002:14.8.1.3 GR18: "the initial cursor position is that represented by the value of the cursor locator at the
*> beginning of the execution of the ACCEPT screen statement") and the one key goes to the second element of the
*> table, which holds spaces; the first keeps its space. A compiler that refuses a form does not translate the
*> program, and one that puts the second occurrence elsewhere starts in the first input item and gives the key to the
*> first element.
*> §2002:13.16.36.2 SR13 is the same rule for the COLUMN clause: it "shall include the PLUS or MINUS phrase, unless
*> the screen description entry also includes a LINE clause with a PLUS or MINUS phrase." S1 and S2 have no COLUMN
*> clause, S4 has COLUMN MINUS, and S5 and S6 have COLUMN 5 with LINE PLUS 1 and with LINE MINUS 1. The second
*> occurrence is in line 3 column 5 in both.
*> §2002:13.16.36.2 SR12 asks for a table with the occurrences of the entry only when the entry, or one subordinate
*> to it, has the TO, FROM or USING clause. The entry of S7 with OCCURS 3 TIMES has a VALUE clause and none of these.
*> Its occurrences are in columns 2 to 4, so the input item after them is in column 5: the enter key ends that ACCEPT
*> with no other key, and the locator, which held zeros, gets 001005 (§2002:14.8.1.3 GR18, GR23).
*> The later texts have the same rules: §2014:13.18.38.2 SR15, §2023:13.18.38.3 SR15; §2014:13.18.38.2 SR14
*> and SR13, §2023:13.18.38.3 SR14 and SR13.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGOCL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE ZERO.
01  T1.
    05  T1-E PIC X OCCURS 2 TIMES.
01  T2.
    05  T2-E PIC X OCCURS 2 TIMES.
01  T3.
    05  T3-E PIC X OCCURS 2 TIMES.
01  T4.
    05  T4-E PIC X OCCURS 2 TIMES.
01  T5.
    05  T5-E PIC X OCCURS 2 TIMES.
01  T6.
    05  T6-E PIC X OCCURS 2 TIMES.
01  WS-I PIC X VALUE SPACE.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "T".
    05  OCCURS 2 TIMES LINE PLUS 1 PIC X USING T1-E.
01  S2.
    05  LINE 5 COLUMN 1 VALUE "T".
    05  OCCURS 2 TIMES LINE MINUS 1 PIC X USING T2-E.
01  S3.
    05  LINE 1 COLUMN 1 VALUE "T".
    05  OCCURS 2 TIMES LINE 2 COLUMN PLUS 2 PIC X USING T3-E.
01  S4.
    05  LINE 1 COLUMN 10 VALUE "T".
    05  OCCURS 2 TIMES LINE 2 COLUMN MINUS 2 PIC X USING T4-E.
01  S5.
    05  LINE 1 COLUMN 1 VALUE "T".
    05  OCCURS 2 TIMES LINE PLUS 1 COLUMN 5 PIC X USING T5-E.
01  S6.
    05  LINE 5 COLUMN 1 VALUE "T".
    05  OCCURS 2 TIMES LINE MINUS 1 COLUMN 5 PIC X USING T6-E.
01  S7.
    05  LINE 1 COLUMN 1 VALUE "T".
    05  OCCURS 3 TIMES COLUMN PLUS 1 VALUE "*".
    05  COLUMN PLUS 1 PIC X USING WS-I.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE SPACES TO T1 T2 T3 T4 T5 T6
    MOVE 003001 TO WS-CUR
    ACCEPT S1 END-ACCEPT
    MOVE 003001 TO WS-CUR
    ACCEPT S2 END-ACCEPT
    MOVE 002005 TO WS-CUR
    ACCEPT S3 END-ACCEPT
    MOVE 002006 TO WS-CUR
    ACCEPT S4 END-ACCEPT
    MOVE 003005 TO WS-CUR
    ACCEPT S5 END-ACCEPT
    MOVE 003005 TO WS-CUR
    ACCEPT S6 END-ACCEPT
    MOVE ZERO TO WS-CUR
    ACCEPT S7 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "LINE PLUS 1=" T1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE MINUS 1=" T2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 2 COLUMN PLUS 2=" T3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 2 COLUMN MINUS 2=" T4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE PLUS 1 COLUMN 5=" T5 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE MINUS 1 COLUMN 5=" T6 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "AFTER THREE OCCURRENCES OF A LITERAL=" WS-CUR "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
