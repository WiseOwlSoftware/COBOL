*>--- conformance-case
*> id: numval_c_separators_of_the_two_formats
*> rules: [2002-AR-15.55.2-5, 2014-AR-15.63.2-5, AR-15.68.3-4,
*>    2002-RV-15.55.3-2, RV-15.68.4-3]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2002:15.55.2 AR5, §2014:15.63.2 AR5 and §2023:15.68.3 AR4: an amount with
*> no LOCALE phrase has a sign before it or, in the second format, +, -, CR
*> or DB after it, the letters "in uppercase or lowercase, or a
*> combination", alphanumeric or national. The period is the decimal and the
*> comma the grouping separator; under DECIMAL-POINT IS COMMA they change
*> places. The second program has that clause.
*> With argument-2 the currency string is the one it holds; the default
*> currency sign counts "if argument-2 is not specified", so $5 beside "EUR"
*> is of neither format and EUR 5 is 5.
*> An argument with both signs, and one with the separators of the other
*> program, set EC-ARGUMENT-FUNCTION to exist.
*> In both formats the currency string stands before the digits, and a sign
*> before the digits stands before it: 1234$ and $-123 are of neither.
*> Fails if CR or DB counts in capitals only, if a national amount is not
*> read, if the clause does not change the separators, or if
*> the default currency sign is taken beside argument-2, or is taken at any place.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. NVCSEP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC -(5)9.99.
01 A PIC X(14).
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "  INCORRECT".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE FUNCTION NUMVAL-C(" - $ 1,234.50 ") TO E
    DISPLAY E
    MOVE FUNCTION NUMVAL-C("$1,234.50 cR") TO E
    DISPLAY E
    MOVE FUNCTION NUMVAL-C(N"$1,234.50 dB") TO E
    DISPLAY E
    MOVE FUNCTION NUMVAL-C(N" 1234. + ") TO E
    DISPLAY E
    MOVE FUNCTION NUMVAL-C("$.5-") TO E
    DISPLAY E
    DISPLAY "TWO SIGNS"
    MOVE "-$1,234.50 CR" TO A
    MOVE FUNCTION NUMVAL-C(A) TO E
    DISPLAY "OTHER SEPARATORS"
    MOVE "$1.234,50" TO A
    MOVE FUNCTION NUMVAL-C(A) TO E
    DISPLAY "CURRENCY AFTER THE DIGITS"
    MOVE "1234$" TO A
    MOVE FUNCTION NUMVAL-C(A) TO E
    DISPLAY "CURRENCY BEFORE THE SIGN"
    MOVE "$-123" TO A
    MOVE FUNCTION NUMVAL-C(A) TO E
    DISPLAY "ARGUMENT-2"
    MOVE "EUR 5" TO A
    MOVE FUNCTION NUMVAL-C(A "EUR") TO E
    DISPLAY E
    DISPLAY "DEFAULT SIGN BESIDE ARGUMENT-2"
    MOVE "$5" TO A
    MOVE FUNCTION NUMVAL-C(A "EUR") TO E
    CALL "NVCSEP2"
    DISPLAY "END"
    STOP RUN.
END PROGRAM NVCSEP.
IDENTIFICATION DIVISION.
PROGRAM-ID. NVCSEP2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC -(5)9,99.
01 A PIC X(14).
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "  INCORRECT".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    DISPLAY "DECIMAL-POINT IS COMMA"
    MOVE FUNCTION NUMVAL-C("$1.234,50") TO E
    DISPLAY E
    MOVE FUNCTION NUMVAL-C(N"$1.234,50 Cr") TO E
    DISPLAY E
    DISPLAY "OTHER SEPARATORS"
    MOVE "$1,234.50" TO A
    MOVE FUNCTION NUMVAL-C(A) TO E
    EXIT PROGRAM.
END PROGRAM NVCSEP2.
