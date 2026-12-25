*>--- conformance-case
*> id: scr-legal-occurs-with-a-line-clause
*> rules: [2002-SR-13.16.36.2-14, 2014-SR-13.18.38.2-15, SR-13.18.38.3-15]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-occurs-with-a-line-clause.in
*> source-format: free
*> portable: unverified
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
*> The later texts have the same rule: §2014:13.18.38.2 SR15, §2023:13.18.38.3 SR15.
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
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE SPACES TO T1 T2 T3 T4
    MOVE 003001 TO WS-CUR
    ACCEPT S1 END-ACCEPT
    MOVE 003001 TO WS-CUR
    ACCEPT S2 END-ACCEPT
    MOVE 002005 TO WS-CUR
    ACCEPT S3 END-ACCEPT
    MOVE 002006 TO WS-CUR
    ACCEPT S4 END-ACCEPT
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
    STOP RUN.
