*>--- conformance-case
*> id: numval_f_letter_case_national_and_native_value
*> rules: [2002-AR-15.56.2-1, 2002-RV-15.56.3-2, 2014-RV-15.64.3-2, RV-15.69.4-2,
*>    2014-AR-15.64.2-1, AR-15.69.3-1, 2002-AR-15.56.2-2,
*>    2014-AR-15.64.2-2, AR-15.69.3-2, 2002-AR-15.56.2-3, 2014-AR-15.64.2-4,
*>    AR-15.69.3-4]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2002:15.56.2 AR1: argument-1 is alphanumeric or national, its E "either
*> an uppercase or lowercase E", with spaces around each part; the
*> digits after the decimal point may be left out. RV2 of
*> §2002:15.56.3: under native arithmetic, which is in effect without an
*> ARITHMETIC clause, the value approximates the number written; it is
*> rounded to two decimals here.
*> The point may stand first or last in the significand: .75 and 5.
*> An exponent of four digits is not the format of 2002, but 2014 has it,
*> so it is not written; an exponent with a decimal point is of no edition
*> and sets EC-ARGUMENT-FUNCTION to exist.
*> The sign of the exponent stands in braces, + or -, in the three
*> editions: 1.5E2 is not the format either.
*> AR2 of the three editions: "the total number of digits in the
*> significand shall not exceed 31" under native arithmetic. 16 digits
*> before the point and 15 after it are 31 and give 12.35; 16 and 16 are
*> 32 and set the condition.
*> AR3 of 2002 (AR4 of 2014 and 2023): the comma is the decimal separator
*> "When the DECIMAL-POINT IS COMMA clause is specified". This program has no
*> such clause, so 1,5E+1 is not the format.
*> Fails if e is refused or read as another letter, if the national text is
*> not read, or if the sign of the exponent is ignored; if an exponent without a sign is
*> taken for a positive one; if no significand is too long under native
*> arithmetic, or the digits of one side of the point alone are counted; if the
*> comma is a decimal separator in every program.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. NVFCASE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC N(12) VALUE N" - 2.5e - 1 ".
01 A PIC X(12) VALUE "1.5E+2.0".
01 E PIC -(5)9.99.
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
    COMPUTE E ROUNDED = FUNCTION NUMVAL-F("1.5E+2")
    DISPLAY E
    COMPUTE E ROUNDED = FUNCTION NUMVAL-F("1.5e+2")
    DISPLAY E
    COMPUTE E ROUNDED = FUNCTION NUMVAL-F(N"2E+1")
    DISPLAY E
    COMPUTE E ROUNDED = FUNCTION NUMVAL-F(N)
    DISPLAY E
    COMPUTE E ROUNDED = FUNCTION NUMVAL-F(" .75 ")
    DISPLAY E
    COMPUTE E ROUNDED = FUNCTION NUMVAL-F("5.E+1")
    DISPLAY E
    COMPUTE E ROUNDED = FUNCTION NUMVAL-F("5.")
    DISPLAY E
    DISPLAY "EXPONENT 2.0"
    COMPUTE E ROUNDED = FUNCTION NUMVAL-F(A)
    DISPLAY "EXPONENT WITHOUT A SIGN"
    MOVE "1.5E2" TO A
    COMPUTE E ROUNDED = FUNCTION NUMVAL-F(A)
    DISPLAY "31 DIGITS"
    COMPUTE E ROUNDED =
        FUNCTION NUMVAL-F("1234567890123456.789012345678901E-14")
    DISPLAY E
    DISPLAY "32 DIGITS"
    COMPUTE E ROUNDED =
        FUNCTION NUMVAL-F("1234567890123456.7890123456789012E-14")
    DISPLAY "COMMA"
    MOVE "1,5E+1" TO A
    COMPUTE E ROUNDED = FUNCTION NUMVAL-F(A)
    DISPLAY "END"
    STOP RUN.
