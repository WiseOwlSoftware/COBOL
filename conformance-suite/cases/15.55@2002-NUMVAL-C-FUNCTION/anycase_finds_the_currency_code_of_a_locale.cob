*>--- conformance-case
*> id: anycase_finds_the_currency_code_of_a_locale
*> rules: [2002-AR-15.55.2-6, 2014-AR-15.63.2-6, AR-15.68.3-5,
*>    2002-RV-15.5-T22.71, 2002-RV-15.5-T22.50, 2002-AR-15.76.2-3,
*>    2002-AR-15.76.2-4, RV-15.6-T21.62]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2002:15.55.2 AR6, §2014:15.63.2 AR6 and §2023:15.68.3 AR5: with LOCALE
*> argument-1 may have a currency string that is "the first three characters
*> of locale field int_curr_symbol", the capital letters of a currency code.
*> "If the ANYCASE keyword is specified, the matching rules for detecting a
*> currency string in argument-1 are case-insensitive", else case sensitive.
*> The program does not know the code of a locale: it asks TEST-NUMVAL-C for
*> each group of three letters whether it is the currency string of L2,
*> before or after the digit. The code it finds is then written in small
*> letters. It is not one of L1, as the two locales have other amounts.
*> Fails if LOCALE takes the currency sign of the program for the locale's, if
*> ANYCASE changes nothing with LOCALE, or if case never matters.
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
01 A PIC X(4).
01 B PIC X(4).
01 S PIC X(4).
01 FOUND PIC X VALUE "N".
01 V PIC 9.
01 E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "5" TO A(4:1) B(1:1)
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 26 OR FOUND = "Y"
        MOVE CAPITALS(I:1) TO A(1:1) B(2:1)
        PERFORM VARYING J FROM 1 BY 1 UNTIL J > 26 OR FOUND = "Y"
            MOVE CAPITALS(J:1) TO A(2:1) B(3:1)
            PERFORM VARYING K FROM 1 BY 1 UNTIL K > 26 OR FOUND = "Y"
                MOVE CAPITALS(K:1) TO A(3:1) B(4:1)
                IF FUNCTION TEST-NUMVAL-C(A LOCALE L2) = 0
                    MOVE A TO S
                    MOVE "Y" TO FOUND
                ELSE
                    IF FUNCTION TEST-NUMVAL-C(B LOCALE L2) = 0
                        MOVE B TO S
                        MOVE "Y" TO FOUND
                    END-IF
                END-IF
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
    IF FUNCTION TEST-NUMVAL-C(S LOCALE L2 ANYCASE) = 0
        DISPLAY "SMALL LETTERS FOUND WITH ANYCASE"
    ELSE
        DISPLAY "SMALL LETTERS NOT FOUND WITH ANYCASE"
    END-IF
    COMPUTE V = FUNCTION NUMVAL-C(S LOCALE L2 ANYCASE)
    MOVE V TO E
    DISPLAY "ANYCASE  " E
    STOP RUN.
