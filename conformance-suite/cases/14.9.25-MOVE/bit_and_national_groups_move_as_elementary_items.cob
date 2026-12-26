*>--- conformance-case
*> id: bit_and_national_groups_move_as_elementary_items
*> rules: [2014-GR-14.9.24.3-4, GR-14.9.25.4-4, 2002-GR-14.8.24.3-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.25.4 GR4: "Bit group items and national group items are
*> treated as elementary items in the MOVE statement." The rule is
*> §2014:14.9.24.3 GR4.
*> BG is moved as a boolean item to an alphanumeric one: the characters 1
*> and 0 and spaces. NG is moved as a national item to a numeric one: the
*> value 12, right-justified. A group move takes the bytes of the groups
*> without conversion, and the receiving items hold other characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. MOVEGRPS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  BG GROUP-USAGE IS BIT.
    05  B1 PIC 1.
    05  B2 PIC 1(2).
01  NG GROUP-USAGE IS NATIONAL.
    05  N1 PIC N.
    05  N2 PIC N.
01  X PIC X(5).
01  N PIC 9(4).
01  E PIC Z(3)9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE B"1" TO B1
    MOVE B"01" TO B2
    MOVE BG TO X
    DISPLAY "[" X "]"
    MOVE N"1" TO N1
    MOVE N"2" TO N2
    MOVE NG TO N
    MOVE N TO E
    DISPLAY "[" E "]"
    STOP RUN.
