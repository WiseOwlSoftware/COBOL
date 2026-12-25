*>--- conformance-case
*> id: numval_c_anycase_and_the_currency_code_of_a_locale
*> rules: [AR-15.68.3-5]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.9, A.4.12]
*> source-format: free
*>---
*> Argument-1 may hold the first three characters of the locale field
*> int_curr_symbol (§2023:15.68.3 AR5b3), the three capital letters of a
*> currency; the locale named has such a code (the harness promises it).
*> The program does not know the letters, so it looks for them: they are
*> the one combination of three letters, before or behind the number,
*> that TEST-NUMVAL-C takes. In small letters the string matches with
*> ANYCASE only (§2023:15.68.3 AR5b1). A compiler that ignores the case
*> always prints ANYCASE NOT NEEDED, one that ignores the word ANYCASE
*> prints NOT TAKEN. NUMVAL-C itself raises EC-ARGUMENT-FUNCTION for the
*> small letters without ANYCASE (§2023:15.3): one that folds the case with
*> every LOCALE prints no INCORRECT.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. NVCANYC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-OTHER-LC-MONETARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ABC PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
01 I PIC 99.
01 J PIC 99.
01 K PIC 99.
01 F PIC 9 VALUE 0.
01 S PIC X(5).
01 FOUND PIC X(5) VALUE SPACES.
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
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 26 OR F = 1
        PERFORM VARYING J FROM 1 BY 1 UNTIL J > 26 OR F = 1
            PERFORM VARYING K FROM 1 BY 1 UNTIL K > 26 OR F = 1
                MOVE "XXX 7" TO S
                PERFORM LETTERS-1
                IF F = 0 MOVE "XXX7" TO S PERFORM LETTERS-1 END-IF
                IF F = 0 MOVE "7 XXX" TO S PERFORM LETTERS-2 END-IF
                IF F = 0 MOVE "7XXX" TO S PERFORM LETTERS-3 END-IF
            END-PERFORM
        END-PERFORM
    END-PERFORM
    IF F = 0 DISPLAY "NO CURRENCY FOUND" STOP RUN END-IF
    MOVE FUNCTION NUMVAL-C(FOUND LOCALE L1) TO E
    DISPLAY "CAPITAL LETTERS " E
    MOVE FUNCTION LOWER-CASE(FOUND LOCALE L1) TO S
    IF FUNCTION TEST-NUMVAL-C(S LOCALE L1) = 0
        DISPLAY "ANYCASE NOT NEEDED"
    ELSE
        DISPLAY "SMALL LETTERS ARE IN ERROR"
    END-IF
    MOVE FUNCTION NUMVAL-C(S LOCALE L1) TO E
    IF FUNCTION TEST-NUMVAL-C(S LOCALE L1 ANYCASE) = 0
        MOVE FUNCTION NUMVAL-C(S LOCALE L1 ANYCASE) TO E
        DISPLAY "ANYCASE         " E
    ELSE
        DISPLAY "NOT TAKEN"
    END-IF
    STOP RUN.
LETTERS-1.
    MOVE ABC (I:1) TO S (1:1)
    MOVE ABC (J:1) TO S (2:1)
    MOVE ABC (K:1) TO S (3:1)
    PERFORM TRY.
LETTERS-2.
    MOVE ABC (I:1) TO S (3:1)
    MOVE ABC (J:1) TO S (4:1)
    MOVE ABC (K:1) TO S (5:1)
    PERFORM TRY.
LETTERS-3.
    MOVE ABC (I:1) TO S (2:1)
    MOVE ABC (J:1) TO S (3:1)
    MOVE ABC (K:1) TO S (4:1)
    PERFORM TRY.
TRY.
    IF FUNCTION TEST-NUMVAL-C(S LOCALE L1) = 0
        MOVE 1 TO F
        MOVE S TO FOUND
    END-IF.
