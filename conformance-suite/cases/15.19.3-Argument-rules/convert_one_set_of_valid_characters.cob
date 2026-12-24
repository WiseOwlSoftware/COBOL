*>--- conformance-case
*> id: convert_one_set_of_valid_characters
*> rules: [AR-15.19.3-5, RV-15.19.4-1]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:15.19.3 AR5: with the source format ANUM, argument-1 "shall be
*> a valid string of characters from the program's alphanumeric coded
*> character set", and any other content is an incorrect value, for
*> which EC-ARGUMENT-FUNCTION is set to exist (§2023:15.3).
*> §2023:15.19.4 RV1: from HEX to ANUM, a value that "does not
*> correspond to a valid set of characters from the alphanumeric coded
*> character set" sets EC-DATA-CONVERSION.
*> Which values are characters is the implementor's (§2023:8.1.2), but
*> both rules speak of one set. So each of the 256 values of two
*> hexadecimal digits, with zeros before them where a character has
*> more digits, sets both conditions or neither, and a value that is a
*> character gives its own digits back (§2023:15.19.4 RV2), A to F or a
*> to f (§2023:3.98). HEX to BYTE puts the bits in the item whether they
*> are a character or not (RV5).
*> The characters of the last line are among those for which §2023:8.1.2
*> asks for an alphanumeric coded character value.
*> Fails if one function takes a value that the other does not, if a
*> character does not keep its digits, or if the last string is refused.
*> What it does not show: where all 256 values are characters, no value
*> is incorrect, neither condition is set, and only the accepted half
*> of both rules is seen. An implementation that ignores both rules
*> alike has the same output.
>>TURN EC-ARGUMENT-FUNCTION EC-DATA-CONVERSION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. ANUMSET.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 DIGS PIC X(16) VALUE "0123456789ABCDEF".
01 I PIC 99.
01 J PIC 99.
01 W PIC 99.
01 D PIC X(16).
01 BACK PIC X(80).
01 C PIC X.
01 Y PIC X.
01 BAD-CONV PIC X.
01 BAD-ARG PIC X.
01 TESTED PIC 9(4) VALUE 0.
01 DIFFER PIC 9(4) VALUE 0.
01 CHANGED PIC 9(4) VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
A-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
A-P.
    MOVE "Y" TO BAD-ARG
    RESUME AT NEXT STATEMENT.
C-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-CONVERSION.
C-P.
    MOVE "Y" TO BAD-CONV
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M-S SECTION.
M-P.
*> W is the number of digits of one character.
    MOVE FUNCTION LENGTH(FUNCTION CONVERT("0" ANUM ANUM HEX)) TO W
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 16
      AFTER J FROM 1 BY 1 UNTIL J > 16
        PERFORM ONE-VALUE
    END-PERFORM
    IF TESTED = 256 AND DIFFER = 0
        DISPLAY "ONE SET OF VALID CHARACTERS"
    ELSE
        DISPLAY "TWO SETS OF VALID CHARACTERS"
    END-IF
    IF CHANGED = 0
        DISPLAY "VALID CHARACTERS KEEP THEIR DIGITS"
    ELSE
        DISPLAY "A VALID CHARACTER CHANGES ITS DIGITS"
    END-IF
    MOVE "N" TO BAD-ARG
    MOVE FUNCTION CONVERT("BCDER 0123456789 -+*/,." ANUM ANUM HEX)
        TO BACK
    IF BAD-ARG = "N"
        DISPLAY "THE EDITING CHARACTERS ARE VALID"
    ELSE
        DISPLAY "EDITING CHARACTERS EXCLUDED"
    END-IF
    STOP RUN.
ONE-VALUE.
    ADD 1 TO TESTED
    MOVE ALL "0" TO D
    MOVE DIGS (I:1) TO D (W - 1:1)
    MOVE DIGS (J:1) TO D (W:1)
    MOVE FUNCTION CONVERT(D (1:W) HEX BYTE) TO C
    MOVE "N" TO BAD-CONV
    MOVE "N" TO BAD-ARG
    MOVE FUNCTION CONVERT(D (1:W) HEX ANUM) TO Y
    MOVE SPACES TO BACK
    MOVE FUNCTION CONVERT(C ANUM ANUM HEX) TO BACK
    IF BAD-CONV NOT = BAD-ARG
        ADD 1 TO DIFFER
    END-IF
    IF BAD-ARG = "N"
      AND FUNCTION UPPER-CASE(BACK (1:W)) NOT = D (1:W)
        ADD 1 TO CHANGED
    END-IF.
