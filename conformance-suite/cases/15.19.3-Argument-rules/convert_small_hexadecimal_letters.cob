*>--- conformance-case
*> id: convert_small_hexadecimal_letters
*> rules: [AR-15.19.3-4]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:15.19.3 AR4: "When the source-format is HEX, argument-1 shall be a
*> valid string of hexadecimal digits". A hexadecimal digit is a "character
*> from the set 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, A, B, C, D, E, and F" where "the
*> letters A-F are equivalent to the letters a-f" (§2023:3.98).
*> So 4a5B, 4c6d and 4e6f are correct strings, the characters X"4A5B",
*> X"4C6D" and X"4E6F", and no condition exists. 4g is no string of
*> hexadecimal digits: the declarative is executed (§2023:15.3), which
*> shows that the checking is on.
*> Fails if a small letter is no hexadecimal digit, or if each small letter
*> is one.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. CNVLOW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 HX PIC X(4).
01 NX PIC N(4) VALUE N"4e6f".
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
D-P.
    DISPLAY "  EC-ARGUMENT-FUNCTION"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M-S SECTION.
M-P.
    DISPLAY "A SMALL AND A CAPITAL LETTER"
    MOVE "4a5B" TO HX
    IF FUNCTION CONVERT(HX HEX ANUM) = X"4A5B"
        DISPLAY "  THE VALUE"
    ELSE
        DISPLAY "  ANOTHER VALUE"
    END-IF
    DISPLAY "TWO SMALL LETTERS"
    MOVE "4c6d" TO HX
    IF FUNCTION CONVERT(HX HEX ANUM) = X"4C6D"
        DISPLAY "  THE VALUE"
    ELSE
        DISPLAY "  ANOTHER VALUE"
    END-IF
    DISPLAY "NATIONAL SMALL LETTERS"
    IF FUNCTION CONVERT(NX HEX ANUM) = X"4E6F"
        DISPLAY "  THE VALUE"
    ELSE
        DISPLAY "  ANOTHER VALUE"
    END-IF
    DISPLAY "NO HEXADECIMAL DIGIT"
    MOVE "4a4g" TO HX
    IF FUNCTION CONVERT(HX HEX ANUM) = X"4A40"
        DISPLAY "  THE VALUE"
    ELSE
        DISPLAY "  ANOTHER VALUE"
    END-IF
    STOP RUN.
