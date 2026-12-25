*>--- conformance-case
*> id: numval_c_reads_the_amount_of_a_locale
*> rules: [2002-AR-15.55.2-6, 2002-RV-15.55-p1, 2014-AR-15.63.2-6, 2014-RV-15.63-p1,
*>    AR-15.68.3-5, 2002-AR-15.55.2-5]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.9, A.4.12]
*> source-format: free
*>---
*> §2002:15.55.2 AR6, §2014:15.63.2 AR6 and §2023:15.68.3 AR5: with LOCALE,
*> category LC_MONETARY of the named locale, else of the current locale, says
*> what an amount looks like, and "If the required locale is not
*> available, the EC-LOCALE-MISSING exception condition is set to exist."
*> A picture with a LOCALE phrase writes 1234567.89 in the form of L1 and
*> of L2, whose separators differ, as the harness promises. NUMVAL-C gives
*> the number back by the locale that wrote it, named or current; the
*> current locale is L2 while L1 is named.
*> Argument-1 "shall contain at least one digit": forty spaces set
*> EC-ARGUMENT-FUNCTION to exist (§2002:15.2, §2014:15.3, §2023:15.3).
*> The text of the other locale is no amount of a locale: "Argument-1 may
*> contain a decimal separator in accordance with locale fields
*> mon_decimal_point, int_frac_digits, and frac_digits", and neither locale
*> takes the other's text (the promise of the harness): each of the two
*> references sets EC-ARGUMENT-FUNCTION to exist. A compiler that takes the
*> last separator for the decimal one in every locale reads both.
*> Fails if LOCALE is ignored, if locale-name-1 is, or if a missing locale
*> goes unnoticed.
>>TURN EC-LOCALE-MISSING EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. NVCLOCS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE
    LOCALE L2 IS SUITE-OTHER-LC-MONETARY
    LOCALE LX IS SUITE-LOCALE-MISSING.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC Z(6)9.99 LOCALE IS L1 SIZE IS 40.
01 B PIC Z(6)9.99 LOCALE IS L2 SIZE IS 40.
01 XA PIC X(40).
01 XB PIC X(40).
01 V PIC 9(7)V99.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "  " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE 1234567.89 TO A B
    MOVE A TO XA
    MOVE B TO XB
    IF XA NOT = XB DISPLAY "TWO FORMS" ELSE DISPLAY "ONE FORM" END-IF
    SET LOCALE LC_MONETARY TO L2
    MOVE 0 TO V
    MOVE FUNCTION NUMVAL-C(XA LOCALE L1) TO V
    IF V = 1234567.89 DISPLAY "L1 NAMED" ELSE DISPLAY "L1 NAMED WRONG" END-IF
    MOVE 0 TO V
    MOVE FUNCTION NUMVAL-C(XB LOCALE) TO V
    IF V = 1234567.89 DISPLAY "L2 CURRENT" ELSE DISPLAY "L2 CURRENT WRONG" END-IF
    SET LOCALE LC_MONETARY TO L1
    MOVE 0 TO V
    MOVE FUNCTION NUMVAL-C(XA LOCALE) TO V
    IF V = 1234567.89 DISPLAY "L1 CURRENT" ELSE DISPLAY "L1 CURRENT WRONG" END-IF
    MOVE 0 TO V
    MOVE FUNCTION NUMVAL-C(XB LOCALE L2) TO V
    IF V = 1234567.89 DISPLAY "L2 NAMED" ELSE DISPLAY "L2 NAMED WRONG" END-IF
    DISPLAY "L1 TEXT, L2 NAMED"
    MOVE FUNCTION NUMVAL-C(XA LOCALE L2) TO V
    DISPLAY "L2 TEXT, L1 NAMED"
    MOVE FUNCTION NUMVAL-C(XB LOCALE L1) TO V
    DISPLAY "NO DIGIT"
    MOVE SPACES TO XA
    MOVE FUNCTION NUMVAL-C(XA LOCALE L1) TO V
    DISPLAY "MISSING"
    MOVE FUNCTION NUMVAL-C("1" LOCALE LX) TO V
    DISPLAY "END"
    STOP RUN.
