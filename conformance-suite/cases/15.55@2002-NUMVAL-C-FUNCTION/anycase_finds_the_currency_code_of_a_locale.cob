*>--- conformance-case
*> id: anycase_finds_the_currency_code_of_a_locale
*> rules: [2002-AR-15.55.2-6, 2014-AR-15.63.2-6, AR-15.68.3-5,
*>    2002-RV-15.5-T22.71, 2002-RV-15.5-T22.50, 2002-AR-15.76.2-3,
*>    2002-AR-15.76.2-4, RV-15.6-T21.62, 2002-FMT-15.55.1]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.9, A.4.12]
*> source-format: free
*>---
*> §2002:15.55.2 AR6, §2014:15.63.2 AR6 and §2023:15.68.3 AR5: with LOCALE
*> argument-1 may have a currency string that is "the first three characters
*> of locale field int_curr_symbol", the capital letters of a currency code.
*> "If the ANYCASE keyword is specified, the matching rules for detecting a
*> currency string in argument-1 are case-insensitive", else case sensitive.
*> The program does not know the code of a locale: it asks TEST-NUMVAL-C for
*> each group of three letters whether it is the currency string of L2,
*> before or after the digit, with and without a space. The code it finds is then written in small
*> letters. NUMVAL-C itself then has an incorrect argument without ANYCASE, so
*> EC-ARGUMENT-FUNCTION is set to exist, and the value 5 with it.
*> Fails if LOCALE takes the currency sign of the program for the locale's, if
*> ANYCASE changes nothing with LOCALE, or if case never matters, in
*> TEST-NUMVAL-C or in NUMVAL-C.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCCODE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L2 IS SUITE-OTHER-LC-MONETARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CAPITALS PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
01 SMALLS PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
01 I PIC 99.
01 J PIC 99.
01 K PIC 99.
01 CODE-3 PIC X(3).
01 T PIC X(5).
01 S PIC X(5).
01 FOUND PIC X VALUE "N".
01 V PIC 9.
01 E PIC X.
PROCEDURE DIVISION.
DECLARATIVES.
ARG-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
ARG-P.
    DISPLAY "INCORRECT ARGUMENT"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 26 OR FOUND = "Y"
        MOVE CAPITALS(I:1) TO CODE-3(1:1)
        PERFORM VARYING J FROM 1 BY 1 UNTIL J > 26 OR FOUND = "Y"
            MOVE CAPITALS(J:1) TO CODE-3(2:1)
            PERFORM VARYING K FROM 1 BY 1 UNTIL K > 26 OR FOUND = "Y"
                MOVE CAPITALS(K:1) TO CODE-3(3:1)
                MOVE SPACES TO T
                STRING CODE-3 "5" DELIMITED BY SIZE INTO T
                PERFORM ASK-P
                MOVE SPACES TO T
                STRING CODE-3 " 5" DELIMITED BY SIZE INTO T
                PERFORM ASK-P
                MOVE SPACES TO T
                STRING "5" CODE-3 DELIMITED BY SIZE INTO T
                PERFORM ASK-P
                MOVE SPACES TO T
                STRING "5 " CODE-3 DELIMITED BY SIZE INTO T
                PERFORM ASK-P
            END-PERFORM
        END-PERFORM
    END-PERFORM
    IF FOUND = "Y" DISPLAY "A CURRENCY CODE" ELSE DISPLAY "NO CODE" END-IF
    COMPUTE V = FUNCTION NUMVAL-C(S LOCALE L2)
    MOVE V TO E
    DISPLAY "CAPITALS " E
    INSPECT S CONVERTING CAPITALS TO SMALLS
    IF FUNCTION TEST-NUMVAL-C(S LOCALE L2) = 0
        DISPLAY "SMALL LETTERS FOUND"
    ELSE
        DISPLAY "SMALL LETTERS NOT FOUND"
    END-IF
    DISPLAY "NUMVAL-C WITHOUT ANYCASE"
    COMPUTE V = FUNCTION NUMVAL-C(S LOCALE L2)
    IF FUNCTION TEST-NUMVAL-C(S LOCALE L2 ANYCASE) = 0
        DISPLAY "SMALL LETTERS FOUND WITH ANYCASE"
    ELSE
        DISPLAY "SMALL LETTERS NOT FOUND WITH ANYCASE"
    END-IF
    COMPUTE V = FUNCTION NUMVAL-C(S LOCALE L2 ANYCASE)
    MOVE V TO E
    DISPLAY "ANYCASE  " E
    STOP RUN.
ASK-P.
    IF FOUND = "N" AND FUNCTION TEST-NUMVAL-C(T LOCALE L2) = 0
        MOVE T TO S
        MOVE "Y" TO FOUND
    END-IF.
