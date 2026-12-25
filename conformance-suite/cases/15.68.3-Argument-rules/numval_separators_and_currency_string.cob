*>--- conformance-case
*> id: numval_separators_and_currency_string
*> rules: [AR-15.67.3-5, AR-15.68.3-2, 2002-AR-15.54.2-3,
*>    2014-AR-15.62.2-5, 2002-AR-15.55.2-2, 2014-AR-15.63.2-2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:15.67.3 AR5: "The character period in argument-1 represents
*> the decimal separator"; under DECIMAL-POINT IS COMMA the comma
*> represents it instead. The first program takes 12.5 as twelve and a
*> half and the second takes 12,5 so; each takes the other separator as
*> an incorrect argument, and §2023:15.3 sets EC-ARGUMENT-FUNCTION to
*> exist.
*> §2023:15.68.3 AR2: argument-2 is of the class of argument-1
*> (alphanumeric, then national), and its leading and trailing spaces
*> are ignored, not one inside it. It "shall contain at least one non-
*> space character" and shall not contain a digit, one of * + - , . or
*> the letters CR or DB in either case: each is an incorrect argument
*> (SPACES to DB lines).
*> Fails if a separator is taken for the other, if the spaces around
*> the currency string count, or if an excluded currency string is
*> taken.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. NVSEP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PER PIC X(4) VALUE "12.5".
01 COM PIC X(4) VALUE "12,5".
01 NPER PIC N(4) VALUE N"12.5".
01 CUR PIC X(4).
01 E PIC -(4)9.99.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "INCORRECT".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE FUNCTION NUMVAL(PER) TO E DISPLAY E
    MOVE FUNCTION NUMVAL(NPER) TO E DISPLAY E
    MOVE FUNCTION NUMVAL(COM) TO E
    CALL "NVCOMMA"
    MOVE " US " TO CUR
    MOVE FUNCTION NUMVAL-C("US 1,234.50" CUR) TO E DISPLAY E
    MOVE FUNCTION NUMVAL-C("-US7.25" "US") TO E DISPLAY E
    MOVE FUNCTION NUMVAL-C("U S 3.75" "U S") TO E DISPLAY E
    MOVE FUNCTION NUMVAL-C(N"F 8.50" N" F ") TO E DISPLAY E
    DISPLAY "SPACES" MOVE SPACES TO CUR PERFORM TRY-CUR
    DISPLAY "DIGIT" MOVE "U1" TO CUR PERFORM TRY-CUR
    DISPLAY "ASTERISK" MOVE "U*" TO CUR PERFORM TRY-CUR
    DISPLAY "PLUS" MOVE "U+" TO CUR PERFORM TRY-CUR
    DISPLAY "MINUS" MOVE "U-" TO CUR PERFORM TRY-CUR
    DISPLAY "COMMA" MOVE "U," TO CUR PERFORM TRY-CUR
    DISPLAY "PERIOD" MOVE "U." TO CUR PERFORM TRY-CUR
    DISPLAY "CR" MOVE "UCR" TO CUR PERFORM TRY-CUR
    DISPLAY "DB" MOVE "dBU" TO CUR PERFORM TRY-CUR
    DISPLAY "NONE" MOVE "UC" TO CUR PERFORM TRY-CUR
    STOP RUN.
TRY-CUR.
    MOVE FUNCTION NUMVAL-C("5" CUR) TO E
    CONTINUE.
END PROGRAM NVSEP.
IDENTIFICATION DIVISION.
PROGRAM-ID. NVCOMMA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PER PIC X(4) VALUE "12.5".
01 COM PIC X(4) VALUE "12,5".
01 E PIC -(4)9,99.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "INCORRECT".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE FUNCTION NUMVAL(COM) TO E DISPLAY E
    MOVE FUNCTION NUMVAL(PER) TO E
    EXIT PROGRAM.
END PROGRAM NVCOMMA.
