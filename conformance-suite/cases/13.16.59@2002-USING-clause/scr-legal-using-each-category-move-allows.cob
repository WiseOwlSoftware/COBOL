*>--- conformance-case
*> id: scr-legal-using-each-category-move-allows
*> rules: [2002-SR-13.16.59.2-2, 2014-SR-13.18.61.2-2, SR-13.18.61.3-2, 2002-SR-13.16.59.2-1, 2014-SR-13.18.61.2-1,
*>    SR-13.18.61.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-using-each-category-move-allows.in
*> source-format: free
*>---
*> §2002:13.16.59.2 SR2: "The category of the data item referenced by identifier-1 shall be a permissible category as
*> a sending operand in a MOVE statement where the receiving operand has the same PICTURE clause as the subject of
*> the entry." The legal side: Table 17 of §2002:14.8.24.2 has nine kinds of sending operand, and each is the USING
*> operand of an item it may be moved to and may receive from (§2002:13.16.59.2 SR1): an alphabetic item, an
*> alphanumeric item, an alphanumeric-edited item, a boolean item, an integer (in a numeric and in a numeric-edited
*> item), a noninteger, a numeric-edited item, a national item and a national-edited item.
*> Each screen item is shorter than its operand, and the enter key ends each ACCEPT with no other key, so each
*> operand gives the item its initial value and gets it back (§2002:14.8.1.3 GR13, GR22): a numeric item as FUNCTION
*> NUMVAL of it, a numeric-edited item as FUNCTION NUMVAL-C of it, the others as a MOVE. The initial value of a
*> screen item comes from its operand as a MOVE to an item of its PICTURE gives it (§2002:14.8.10.3 GR12: "in
*> accordance with the MOVE statement rules"; the rule of the clause names that MOVE), aligned as §2002:14.5.8 says:
*> an alphabetic, alphanumeric or national item "at the leftmost character position in the data item with space fill
*> or truncation to the right", a boolean item "at the leftmost boolean position in the data item with zero fill or
*> truncation to the right", a numeric item "by decimal point".
*> ABCD in an item of two characters comes back as AB and two spaces; the edited IJ KL in an item of three characters
*> as IJ and three spaces; the boolean 101 in an item of two positions as 100; 1234 in an item of two digits as 0034;
*> 5678 in an item Z9 as 0078; 1.25 in an item 9.9 as 1.20; the edited 4,321 in an item of two digits as 21 after
*> three spaces; the national MNOP in an item of two characters as MN and two spaces; the edited national QR ST in an
*> item of three characters as QR and three spaces. A compiler that refuses one of the categories does not translate
*> the program; one that does not read the operand, or does not write it, leaves it as it was or gives another value.
*> The national items are in a record of their own, because the columns a national character takes are the
*> implementor's.
*> §2002:13.16.59.2 SR1 is the rule for the other direction: the item is "a permissible category as a receiving
*> operand" of the screen item. The items of the first, second, fourth, fifth and eighth kinds have the category of
*> their screen item, and each gets the content of the screen item back.
*> The later texts have the same rule: §2014:13.18.61.2 SR2 and SR1, §2023:13.18.61.3 SR2 and SR1.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGUCA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  U01 PIC A(4) VALUE "ABCD".
01  U02 PIC X(4) VALUE "EFGH".
01  U03 PIC XXBXX.
01  U04 PIC 1(3) VALUE B"101".
01  U05 PIC 9(4) VALUE 1234.
01  U06 PIC 9(4) VALUE 5678.
01  U07 PIC 9V99 VALUE 1.25.
01  U08 PIC Z,ZZ9.
01  U09 PIC N(4) VALUE N"MNOP".
01  U10 PIC NNBNN.
01  WS-ED PIC 9.99.
01  R04 PIC X(5) VALUE "NONE".
01  R09 PIC X(5) VALUE "NONE".
01  R10 PIC X(5) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC A(2) USING U01.
    05  LINE 2 COLUMN 1 PIC X(2) USING U02.
    05  LINE 3 COLUMN 1 PIC X(3) USING U03.
    05  LINE 4 COLUMN 1 PIC 1(2) USING U04.
    05  LINE 5 COLUMN 1 PIC 9(2) USING U05.
    05  LINE 6 COLUMN 1 PIC Z9 USING U06.
    05  LINE 7 COLUMN 1 PIC 9.9 USING U07.
    05  LINE 8 COLUMN 1 PIC 9(2) USING U08.
01  S2.
    05  LINE 1 COLUMN 1 PIC N(2) USING U09.
    05  LINE 2 COLUMN 1 PIC N(3) USING U10.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "IJKL" TO U03
    MOVE 4321 TO U08
    MOVE N"QRST" TO U10
    ACCEPT S1 END-ACCEPT
    ACCEPT S2 END-ACCEPT
    IF U04 = B"100"
        MOVE "SAME" TO R04
    ELSE
        MOVE "OTHER" TO R04
    END-IF
    IF U09 = N"MN  "
        MOVE "SAME" TO R09
    ELSE
        MOVE "OTHER" TO R09
    END-IF
    IF U10 = N"QR   "
        MOVE "SAME" TO R10
    ELSE
        MOVE "OTHER" TO R10
    END-IF
    MOVE U07 TO WS-ED
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHABETIC=" U01 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC=" U02 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC-EDITED=" U03 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "BOOLEAN IS 100=" R04 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "INTEGER IN A NUMERIC ITEM=" U05 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "INTEGER IN A NUMERIC-EDITED ITEM=" U06 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NONINTEGER=" WS-ED "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC-EDITED=" U08 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL IS MN AND TWO SPACES=" R09 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL-EDITED IS QR AND THREE SPACES=" R10 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
