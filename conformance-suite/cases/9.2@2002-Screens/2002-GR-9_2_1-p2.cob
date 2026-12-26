*>--- conformance-case
*> id: 2002-GR-9_2_1-p2
*> rules: [2002-GR-9.2.1-p2, 2014-GR-9.2.1-p2, GR-9.2.1-p2, DOC-A.4.2-21, 2014-DOC-A.4.1-21, 2002-GR-14.8.1.3-18,
*>    2014-GR-14.9.1.3-18, GR-14.9.1.4-18, 2002-GR-13.16.3.2-4,
*>    2014-GR-13.18.3.2-4, GR-13.18.3.3-4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-9_2_1-p2.in
*> source-format: free
*>---
*> §2002:9.2.1 p2: "A field may range in size from one character to the maximum number of characters permitted on the
*> screen." and "The order of fields is determined by the order of declaration of screen items in a screen description
*> entry." The four input items are declared in an order that is not that of their lines, the second in a group of its
*> own, and the first three have the AUTO clause, which moves the cursor to the next field (§2002:13.16.3.2 GR4). The
*> third is a field of one character. The keys ABCDEFXGHI and the enter key fill the items in the order of declaration.
*> The program has no CURSOR clause, and "If the CURSOR clause is not specified, the initial cursor position during the
*> execution of an ACCEPT screen statement is the start of the first input field declared within screen-name-1"
*> (§2002:14.8.1.3 GR18 a): the first key goes to the item on line 5. A compiler that starts at the topmost item puts
*> ABC there. A compiler that orders the fields by their place on the screen, passes the item of the inner group, or
*> does not take a field of one character, shows other contents. The standard input holds the keys of the operator; a
*> line end is the enter key.
*> The later texts have the same rules: §2014:9.2.1 p2, §2023:9.2.1 p2, §2014:14.9.1.3 GR18, §2023:14.9.1.4 GR18.
IDENTIFICATION DIVISION.
PROGRAM-ID. FLDORDER.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "???".
01  WS-B PIC X(3) VALUE "???".
01  WS-D PIC X VALUE "?".
01  WS-C PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 5 COLUMN 1 PIC X(3) TO WS-A AUTO.
    05  G1.
        10  LINE 1 COLUMN 1 PIC X(3) TO WS-B AUTO.
    05  LINE 2 COLUMN 1 PIC X TO WS-D AUTO.
    05  LINE 3 COLUMN 1 PIC X(3) TO WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "DECLARED FIRST, LINE 5=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DECLARED SECOND, LINE 1=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DECLARED THIRD, ONE CHARACTER=" WS-D "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DECLARED FOURTH, LINE 3=" WS-C "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
