*>--- conformance-case
*> id: boolean_literal_values
*> rules: [SR-8.3.3.4.3-2, SR-8.3.3.4.3-3, GR-8.3.3.4.4-1, GR-8.3.3.4.4-3, GR-8.3.3.4.4-4, GR-8.3.3.4.4-5,
*>    GR-8.3.3.4.4-6, GR-8.3.3.4.4-7, GR-8.3.3.4.4-2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:8.3.3.4.4. INTEGER-OF-BOOLEAN gives the number of a value and LENGTH its boolean positions, so the value is seen without
*> another literal of the same kind.
*>  BITS    GR1, GR3: B"0110" is the four characters 0110, number 6, the separators no part of it; B'0110' is the same.
*>  DIGITS  GR5: the hexadecimal digits 0 to F are the numbers 0 to 15 in four positions each, in capitals and small letters: the
*>          literal of 16 digits has 64 positions, and 16 of the 16 groups of four have their own number.
*>  EQUIV   GR6: BX"5A" is B"01011010", in either separators, 8 positions, number 90.
*>  EMPTY   GR4, GR7: B"" and BX"" are literals of zero length.
*> Fails if a separator is counted, if a digit has another value or other positions, or if the empty literal has a position.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8BOO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B4 PIC 1(4).
01 B8 PIC 1(8).
01 B64 PIC 1(64).
01 I PIC 99.
01 P PIC 99.
01 GOOD PIC 99.
01 E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION INTEGER-OF-BOOLEAN(B"0110") TO E
    DISPLAY "BITS " E
    MOVE FUNCTION LENGTH(B"0110") TO E
    DISPLAY "BITS LENGTH " E
    MOVE B'0110' TO B4
    IF B4(1:1) = B"0" AND B4(2:1) = B"1" AND B4(3:1) = B"1" AND B4(4:1) = B"0" AND B4 = B"0110"
        DISPLAY "BITS SAME"
    ELSE
        DISPLAY "BITS DIFFER"
    END-IF
    MOVE FUNCTION LENGTH(BX"0123456789ABCDEF") TO E
    DISPLAY "DIGITS LENGTH " E
    MOVE BX"0123456789ABCDEF" TO B64
    PERFORM COUNT-DIGITS
    MOVE BX'0123456789abcdef' TO B64
    PERFORM COUNT-DIGITS
    MOVE FUNCTION INTEGER-OF-BOOLEAN(BX"5A") TO E
    DISPLAY "EQUIV " E
    MOVE FUNCTION LENGTH(BX"5A") TO E
    DISPLAY "EQUIV LENGTH " E
    MOVE BX'5A' TO B8
    IF B8 = B"01011010" DISPLAY "EQUIV SAME" ELSE DISPLAY "EQUIV DIFFERS" END-IF
    MOVE FUNCTION LENGTH(B"") TO E
    DISPLAY "EMPTY " E
    MOVE FUNCTION LENGTH(B'') TO E
    DISPLAY "EMPTY " E
    MOVE FUNCTION LENGTH(BX"") TO E
    DISPLAY "EMPTY " E
    MOVE FUNCTION LENGTH(BX'') TO E
    DISPLAY "EMPTY " E
    STOP RUN.
COUNT-DIGITS.
    MOVE 0 TO GOOD
    PERFORM VARYING I FROM 0 BY 1 UNTIL I > 15
        COMPUTE P = 4 * I + 1
        IF FUNCTION INTEGER-OF-BOOLEAN(B64(P:4)) = I ADD 1 TO GOOD END-IF
    END-PERFORM
    MOVE GOOD TO E
    DISPLAY "DIGITS " E.
