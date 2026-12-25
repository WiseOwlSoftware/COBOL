*>--- conformance-case
*> id: scr-show-full-each-category
*> rules: [2002-GR-13.16.24.2-3, 2014-GR-13.18.26.2-3, GR-13.18.26.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-full-each-category.in
*> source-format: free
*>---
*> §2002:13.16.24.2 GR3: "The effect of the FULL clause is to reject the normal termination key unless that clause is
*> satisfied." The test 2002-GR-13_16_24_2-3 shows an alphanumeric item. This one shows a space inside such an item,
*> and the other categories.
*> Each ACCEPT statement names one item with FULL, and the operator's first key is the enter key. Where the initial
*> value satisfies the clause, that key ends the ACCEPT and the item is transferred as it was. Where it does not, the
*> key is rejected, three keys fill the item from its first position to its last, whether a key replaces a character or
*> is put before it, and the second enter key ends the ACCEPT. A compiler that rejects an enter key it should take
*> gives the item the keys of a later line, and one that takes a key it should reject leaves the item as it was; both
*> move every later line of the input by one, down to the last ACCEPT, which gets END.
*> GR3 a), an alphanumeric or alphanumeric-edited item: "either the entire item shall contain spaces, or both the first
*> and last character positions shall contain non-space characters". The item A C has a space between two such
*> characters and satisfies the clause. The item of PICTURE XBX satisfies it with A C and with three spaces, and not
*> with A and two spaces, which a compiler that looks at the first position alone takes.
*> An item with a space first and a character last does not satisfy the clause either: a second item of each of these
*> categories holds two spaces and C, and is keyed after the rejected key. GR3 b) has the same words for a national and
*> a national-edited item: the items of PICTURE N(3) and NBN take the same four values.
*> GR3 c), a numeric or numeric-edited item: "either the value shall be zero, or there shall be no digit position in
*> which zero suppression has taken effect". The value 0 satisfies the clause in 9(3) and in ZZ9, where two digit
*> positions are suppressed. The value 5 satisfies it in 9(3), whose digits are never suppressed, and 123 satisfies it
*> in ZZ9, but 5 in ZZ9 does not: the first two digit positions are suppressed.
*> GR3 d), a boolean item: "the entire item shall contain boolean '0' or '1' characters". The item with 010 satisfies
*> it: a compiler that takes a 0 for an empty position rejects the key.
*> The later texts have the same rule: §2014:13.18.26.2 GR3, §2023:13.18.26.3 GR3. The standard input holds the keys of
*> the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPFULLC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  A1 PIC X(3) VALUE "A C".
01  SRC-AC PIC X(2) VALUE "AC".
01  SRC-SP PIC X(2) VALUE SPACES.
01  SRC-A PIC X(2) VALUE "A".
01  SRC-C PIC X(2) VALUE " C".
01  E4 PIC X(3) VALUE "???".
01  E1 PIC X(3) VALUE "???".
01  E2 PIC X(3) VALUE "???".
01  E3 PIC X(3) VALUE "???".
01  N1 PIC N(3) VALUE N"A C".
01  N2 PIC N(3) VALUE N"   ".
01  N3 PIC N(3) VALUE N"A  ".
01  NAT-AC PIC N(2) VALUE N"AC".
01  NAT-SP PIC N(2) VALUE N"  ".
01  NAT-A PIC N(2) VALUE N"A ".
01  NAT-C PIC N(2) VALUE N" C".
01  N4 PIC N(3) VALUE N"  C".
01  M4 PIC N(3) VALUE N"???".
01  M1 PIC N(3) VALUE N"???".
01  M2 PIC N(3) VALUE N"???".
01  M3 PIC N(3) VALUE N"???".
01  Z1 PIC 9(3) VALUE 0.
01  Z2 PIC 9(3) VALUE 0.
01  U1 PIC 9(3) VALUE 5.
01  U2 PIC 9(3) VALUE 123.
01  U3 PIC 9(3) VALUE 5.
01  B1 PIC 1(3) VALUE B"010".
01  WS-END PIC X(3) VALUE "???".
01  FLAGS.
    05  C1 PIC X(5) VALUE "NONE".
    05  C2 PIC X(5) VALUE "NONE".
    05  C3 PIC X(5) VALUE "NONE".
    05  C4 PIC X(5) VALUE "NONE".
    05  C5 PIC X(5) VALUE "NONE".
    05  C6 PIC X(5) VALUE "NONE".
    05  C7 PIC X(5) VALUE "NONE".
    05  C8 PIC X(5) VALUE "NONE".
    05  C9 PIC X(5) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S01.
    05  LINE 1 COLUMN 1 PIC X(3) USING A1 FULL.
01  S02.
    05  LINE 1 COLUMN 1 PIC XBX FROM SRC-AC TO E1 FULL.
01  S03.
    05  LINE 1 COLUMN 1 PIC XBX FROM SRC-SP TO E2 FULL.
01  S04.
    05  LINE 1 COLUMN 1 PIC XBX FROM SRC-A TO E3 FULL.
01  S05.
    05  LINE 1 COLUMN 1 PIC N(3) USING N1 FULL.
01  S06.
    05  LINE 1 COLUMN 1 PIC N(3) USING N2 FULL.
01  S07.
    05  LINE 1 COLUMN 1 PIC N(3) USING N3 FULL.
01  S08.
    05  LINE 1 COLUMN 1 PIC NBN FROM NAT-AC TO M1 FULL.
01  S09.
    05  LINE 1 COLUMN 1 PIC NBN FROM NAT-SP TO M2 FULL.
01  S10.
    05  LINE 1 COLUMN 1 PIC NBN FROM NAT-A TO M3 FULL.
01  S11.
    05  LINE 1 COLUMN 1 PIC 9(3) USING Z1 FULL.
01  S12.
    05  LINE 1 COLUMN 1 PIC ZZ9 USING Z2 FULL.
01  S13.
    05  LINE 1 COLUMN 1 PIC 9(3) USING U1 FULL.
01  S14.
    05  LINE 1 COLUMN 1 PIC ZZ9 USING U2 FULL.
01  S15.
    05  LINE 1 COLUMN 1 PIC ZZ9 USING U3 FULL.
01  S16.
    05  LINE 1 COLUMN 1 PIC 1(3) USING B1 FULL.
01  S17.
    05  LINE 1 COLUMN 1 PIC XBX FROM SRC-C TO E4 FULL.
01  S18.
    05  LINE 1 COLUMN 1 PIC N(3) USING N4 FULL.
01  S19.
    05  LINE 1 COLUMN 1 PIC NBN FROM NAT-C TO M4 FULL.
01  S20.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-END.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S01 END-ACCEPT
    ACCEPT S02 END-ACCEPT
    ACCEPT S03 END-ACCEPT
    ACCEPT S04 END-ACCEPT
    ACCEPT S05 END-ACCEPT
    ACCEPT S06 END-ACCEPT
    ACCEPT S07 END-ACCEPT
    ACCEPT S08 END-ACCEPT
    ACCEPT S09 END-ACCEPT
    ACCEPT S10 END-ACCEPT
    ACCEPT S11 END-ACCEPT
    ACCEPT S12 END-ACCEPT
    ACCEPT S13 END-ACCEPT
    ACCEPT S14 END-ACCEPT
    ACCEPT S15 END-ACCEPT
    ACCEPT S16 END-ACCEPT
    ACCEPT S17 END-ACCEPT
    ACCEPT S18 END-ACCEPT
    ACCEPT S19 END-ACCEPT
    ACCEPT S20 END-ACCEPT
    IF N1 = N"A C"
        MOVE "SAME" TO C1
    ELSE
        MOVE "OTHER" TO C1
    END-IF
    IF N2 = N"   "
        MOVE "SAME" TO C2
    ELSE
        MOVE "OTHER" TO C2
    END-IF
    IF N3 = N"XYZ"
        MOVE "SAME" TO C3
    ELSE
        MOVE "OTHER" TO C3
    END-IF
    IF M1 = N"A C"
        MOVE "SAME" TO C4
    ELSE
        MOVE "OTHER" TO C4
    END-IF
    IF M2 = N"   "
        MOVE "SAME" TO C5
    ELSE
        MOVE "OTHER" TO C5
    END-IF
    IF M3 = N"X Y"
        MOVE "SAME" TO C6
    ELSE
        MOVE "OTHER" TO C6
    END-IF
    IF B1 = B"010"
        MOVE "SAME" TO C7
    ELSE
        MOVE "OTHER" TO C7
    END-IF
    IF N4 = N"XYZ"
        MOVE "SAME" TO C8
    ELSE
        MOVE "OTHER" TO C8
    END-IF
    IF M4 = N"X Y"
        MOVE "SAME" TO C9
    ELSE
        MOVE "OTHER" TO C9
    END-IF
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC, A SPACE INSIDE=" A1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC-EDITED, A SPACE INSIDE=" E1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC-EDITED, ALL SPACES=" E2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC-EDITED, A PART, THEN KEYED=" E3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL IS A C " C1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL IS ALL SPACES " C2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL, A PART, THEN KEYED XYZ " C3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL-EDITED IS A C " C4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL-EDITED IS ALL SPACES " C5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL-EDITED, A PART, THEN KEYED X Y " C6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC, VALUE ZERO=" Z1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC-EDITED, VALUE ZERO=" Z2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC, NOT ZERO=" U1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC-EDITED, NOTHING SUPPRESSED=" U2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC-EDITED, SUPPRESSED, THEN KEYED=" U3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "BOOLEAN IS 010 " C7 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHANUMERIC-EDITED, THE LAST ONLY, THEN KEYED=" E4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL, THE LAST ONLY, THEN KEYED XYZ " C8 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NATIONAL-EDITED, THE LAST ONLY, THEN KEYED X Y " C9 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LAST ACCEPT=" WS-END DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
