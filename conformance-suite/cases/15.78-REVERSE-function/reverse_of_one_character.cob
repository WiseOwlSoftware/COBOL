*>--- conformance-case
*> id: reverse_of_one_character
*> rules: [AR-15.78.3-1, 2014-AR-15.73.2-1, 2002-AR-15.65.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:15.78.3 AR1 (§2014:15.73.2 AR1, §2002:15.65.2 AR1): argument-1
*> "shall be at least one character position in length". An argument of
*> exactly one position, a data item and a literal, is legal: its reverse
*> is the character itself, and with checking on no EC-ARGUMENT-FUNCTION
*> is raised.
*> Fails if a compiler asks for more than one position: it refuses the
*> program, or RAISED is displayed.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. REVONE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X1 PIC X VALUE "Q".
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "RAISED".
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    DISPLAY "ITEM    [" FUNCTION REVERSE(X1) "]"
    DISPLAY "LITERAL [" FUNCTION REVERSE("R") "]"
    STOP RUN.
