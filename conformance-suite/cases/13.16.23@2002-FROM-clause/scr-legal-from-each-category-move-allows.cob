*>--- conformance-case
*> id: scr-legal-from-each-category-move-allows
*> rules: [2002-SR-13.16.23.2-2, 2014-SR-13.18.25.2-2, SR-13.18.25.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-from-each-category-move-allows.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.23.2 SR2: "The category of identifier-1 and literal-1 shall be a permissible category as a sending
*> operand in a MOVE statement where the receiving operand has the same PICTURE clause as the subject of the entry."
*> The legal side: Table 17 of §2002:14.8.24.2 has nine kinds of sending operand, and each is the FROM operand of an
*> item it may be moved to: an alphabetic item, an alphanumeric item (to an alphanumeric, a numeric, an
*> alphanumeric-edited and a boolean item), an alphanumeric-edited item, a boolean item, an integer (to an
*> alphanumeric, a numeric and a numeric-edited item), a noninteger, a numeric-edited item, a national item (to a
*> national and a national-edited item) and a national-edited item; and an alphanumeric, a numeric, a boolean and a
*> national literal. Every kind of receiving item of the table is the subject of an entry.
*> Each screen item also has a TO clause, and the enter key ends each ACCEPT with no other key, so each item gives
*> its initial value to its TO item (§2002:14.8.1.3 GR22): a numeric item as FUNCTION NUMVAL of it, a numeric-edited
*> item as FUNCTION NUMVAL-C of it, the others as a MOVE. The initial value of a screen item comes from its operand
*> as a MOVE to an item of its PICTURE gives it (§2002:14.8.10.3 GR12: "in accordance with the MOVE statement rules";
*> the rule of the clause names that MOVE), aligned as §2002:14.5.8 says: an alphabetic, alphanumeric or national
*> item "at the leftmost character position in the data item with space fill or truncation to the right", a boolean
*> item "at the leftmost boolean position in the data item with zero fill or truncation to the right", a numeric item
*> "by decimal point".
*> The edited operands hold E F, the digit 7 after a space, and the national I J, each put there by a MOVE before the
*> ACCEPT. The boolean and the national results are compared with literals, and the noninteger is shown through an
*> edited item. A compiler that refuses one of the categories does not translate the program, and one that does not
*> convert as MOVE does gives another value. The national items are in a record of their own, because the columns a
*> national character takes are the implementor's.
*> The later texts have the same rule: §2014:13.18.25.2 SR2, §2023:13.18.25.3 SR2.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGFCA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-ALPHA PIC A(2) VALUE "AB".
01  WS-ALNUM PIC X(2) VALUE "CD".
01  WS-DIGITS PIC X(2) VALUE "12".
01  WS-BITS PIC X(2) VALUE "10".
01  WS-ANED PIC XBX.
01  WS-BOOL PIC 1(2) VALUE B"10".
01  WS-INT PIC 9(2) VALUE 42.
01  WS-DEC PIC 9V9 VALUE 4.5.
01  WS-NED PIC Z9.
01  WS-NAT PIC N(2) VALUE N"GH".
01  WS-NTED PIC NBN.
01  D01 PIC A(3) VALUE "???".
01  D02 PIC X(3) VALUE "???".
01  D03 PIC 9(3) VALUE 999.
01  D04 PIC X(3) VALUE "???".
01  D05 PIC 1(2) VALUE B"00".
01  D06 PIC X(4) VALUE "????".
01  D07 PIC 1(3) VALUE B"000".
01  D08 PIC X(3) VALUE "???".
01  D09 PIC 9(3) VALUE 999.
01  D10 PIC 9(3) VALUE 999.
01  D11 PIC 9V9 VALUE 9.9.
01  D12 PIC 9(2) VALUE 99.
01  D13 PIC X(3) VALUE "???".
01  D14 PIC 9(2) VALUE 99.
01  D15 PIC 1 VALUE B"0".
01  N1 PIC N(3) VALUE N"???".
01  N2 PIC N(3) VALUE N"???".
01  N3 PIC N(4) VALUE N"????".
01  N4 PIC N(2) VALUE N"??".
01  WS-ED PIC 9.9.
01  R05 PIC X(5) VALUE "NONE".
01  R07 PIC X(5) VALUE "NONE".
01  R15 PIC X(5) VALUE "NONE".
01  RN1 PIC X(5) VALUE "NONE".
01  RN2 PIC X(5) VALUE "NONE".
01  RN3 PIC X(5) VALUE "NONE".
01  RN4 PIC X(5) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC A(3) FROM WS-ALPHA TO D01.
    05  LINE 1 COLUMN 21 PIC X(3) FROM WS-ALNUM TO D02.
    05  LINE 2 COLUMN 1 PIC 9(3) FROM WS-DIGITS TO D03.
    05  LINE 2 COLUMN 21 PIC XBX FROM WS-ALNUM TO D04.
    05  LINE 3 COLUMN 1 PIC 1(2) FROM WS-BITS TO D05.
    05  LINE 3 COLUMN 21 PIC X(4) FROM WS-ANED TO D06.
    05  LINE 4 COLUMN 1 PIC 1(3) FROM WS-BOOL TO D07.
    05  LINE 4 COLUMN 21 PIC X(3) FROM WS-INT TO D08.
    05  LINE 5 COLUMN 1 PIC 9(3) FROM WS-INT TO D09.
    05  LINE 5 COLUMN 21 PIC ZZ9 FROM WS-INT TO D10.
    05  LINE 6 COLUMN 1 PIC 9.9 FROM WS-DEC TO D11.
    05  LINE 6 COLUMN 21 PIC 9(2) FROM WS-NED TO D12.
    05  LINE 7 COLUMN 1 PIC X(3) FROM "KL" TO D13.
    05  LINE 7 COLUMN 21 PIC 9(2) FROM 5 TO D14.
    05  LINE 8 COLUMN 1 PIC 1 FROM B"1" TO D15.
01  S2.
    05  LINE 1 COLUMN 1 PIC N(3) FROM WS-NAT TO N1.
    05  LINE 2 COLUMN 1 PIC NBN FROM WS-NAT TO N2.
    05  LINE 3 COLUMN 1 PIC N(4) FROM WS-NTED TO N3.
    05  LINE 4 COLUMN 1 PIC N(2) FROM N"MN" TO N4.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "EF" TO WS-ANED
    MOVE 7 TO WS-NED
    MOVE N"IJ" TO WS-NTED
    ACCEPT S1 END-ACCEPT
    ACCEPT S2 END-ACCEPT
    IF D05 = B"10"
        MOVE "SAME" TO R05
    ELSE
        MOVE "OTHER" TO R05
    END-IF
    IF D07 = B"100"
        MOVE "SAME" TO R07
    ELSE
        MOVE "OTHER" TO R07
    END-IF
    IF D15 = B"1"
        MOVE "SAME" TO R15
    ELSE
        MOVE "OTHER" TO R15
    END-IF
    IF N1 = N"GH "
        MOVE "SAME" TO RN1
    ELSE
        MOVE "OTHER" TO RN1
    END-IF
    IF N2 = N"G H"
        MOVE "SAME" TO RN2
    ELSE
        MOVE "OTHER" TO RN2
    END-IF
    IF N3 = N"I J "
        MOVE "SAME" TO RN3
    ELSE
        MOVE "OTHER" TO RN3
    END-IF
    IF N4 = N"MN"
        MOVE "SAME" TO RN4
    ELSE
        MOVE "OTHER" TO RN4
    END-IF
    MOVE D11 TO WS-ED
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHABETIC TO ALPHABETIC=" D01 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC TO ALPHANUMERIC=" D02 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC TO NUMERIC=" D03 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC TO ALPHANUMERIC-EDITED=" D04 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC TO BOOLEAN IS 10=" R05 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC-EDITED TO ALPHANUMERIC=" D06 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "BOOLEAN TO BOOLEAN IS 100=" R07 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "INTEGER TO ALPHANUMERIC=" D08 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "INTEGER TO NUMERIC=" D09 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "INTEGER TO NUMERIC-EDITED=" D10 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NONINTEGER TO NUMERIC-EDITED=" WS-ED "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC-EDITED TO NUMERIC=" D12 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC LITERAL=" D13 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC LITERAL=" D14 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "BOOLEAN LITERAL IS 1=" R15 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL TO NATIONAL IS GH AND A SPACE=" RN1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL TO NATIONAL-EDITED IS G H=" RN2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL-EDITED TO NATIONAL IS I J AND A SPACE=" RN3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL LITERAL IS MN=" RN4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
