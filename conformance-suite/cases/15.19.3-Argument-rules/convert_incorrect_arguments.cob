*>--- conformance-case
*> id: convert_incorrect_arguments
*> rules: [AR-15.19.3-1, AR-15.19.3-4]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:15.19.3 AR1 and AR4: an argument-1 of zero length, digits with
*> a character that is no hexadecimal digit, and an odd number of
*> digits, which is no whole number of bytes, are incorrect values, so
*> EC-ARGUMENT-FUNCTION is set to exist (§2023:15.3) and the
*> declarative is executed. The group has as many characters as its
*> table has occurrences: none, then two. The value of the same
*> functions for correct arguments follows.
*> Fails if an incorrect argument gives a value, or a correct one the
*> condition.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. CNVBAD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 0.
01 G.
  05 C PIC X OCCURS 0 TO 5 DEPENDING ON K.
01 HX PIC X(4) VALUE "41G2".
01 R PIC X(4) VALUE "NONE".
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
    DISPLAY "ZERO LENGTH"
    MOVE FUNCTION CONVERT(G ANY ANUM HEX) TO R
    DISPLAY "  " R
    MOVE 2 TO K
    MOVE X"41" TO C (1)
    MOVE X"5A" TO C (2)
    DISPLAY "TWO CHARACTERS"
    MOVE FUNCTION CONVERT(G ANY ANUM HEX) TO R
    DISPLAY "  " R
    DISPLAY "NOT A DIGIT"
    IF FUNCTION CONVERT(HX HEX ANUM) = X"4152"
        DISPLAY "  A VALUE"
    ELSE
        DISPLAY "  ANOTHER VALUE"
    END-IF
    MOVE "4152" TO HX
    DISPLAY "THREE DIGITS"
    IF FUNCTION CONVERT(HX (1:3) HEX ANUM) = X"41"
        DISPLAY "  A VALUE"
    ELSE
        DISPLAY "  ANOTHER VALUE"
    END-IF
    DISPLAY "FOUR DIGITS"
    IF FUNCTION CONVERT(HX HEX ANUM) = X"4152"
        DISPLAY "  A VALUE"
    ELSE
        DISPLAY "  ANOTHER VALUE"
    END-IF
    STOP RUN.
