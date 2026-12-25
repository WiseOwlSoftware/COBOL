*>--- conformance-case
*> id: case_functions_without_a_locale
*> rules: [RV-15.57.4-4, RV-15.97.4-4, 2014-RV-15.53.3-4, 2014-RV-15.90.3-4,
*>    2002-RV-15.45.3-2, 2002-RV-15.78.3-2]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2014:15.53.3 RV4: "When a locale is not in effect, the implementor defines the correspondence of uppercase letters to
*> lowercase letters"; §2014:15.90.3 RV4 the same for UPPER-CASE. The correspondence is then the implementor's and no
*> locale's: the current locale "has effect only for compilation units using language features that reference a locale"
*> (§2014:8.2), and NOLOCMAP uses none.
*> So its results for the 52 letters are the same before and after another program makes the system default locale and then
*> the user default locale the current one. An implementation whose functions follow the current locale fails where one of the
*> two maps a letter in another way (Turkish: the letter I). The same for LC_CTYPE of L1 and then of L2, which do map a letter
*> of the basic alphabet differently, so one of the two differs from the first result if the functions follow it.
*> §2002:15.45.3 RV2 and §2002:15.78.3 RV2 name the locale's correspondence only "When a locale is in effect for character
*> classification", and NOLOCMAP has no CHARACTER CLASSIFICATION clause.
*> Not shown, because it is the implementor's: the map itself.
IDENTIFICATION DIVISION.
PROGRAM-ID. NOLOC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE
    LOCALE L2 IS SUITE-OTHER-LC-CTYPE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SAME-RESULT PIC X.
PROCEDURE DIVISION.
M1.
    CALL "NOLOCMAP" USING SAME-RESULT
    SET LOCALE LC_ALL TO SYSTEM-DEFAULT
    CALL "NOLOCMAP" USING SAME-RESULT
    IF SAME-RESULT = "Y" DISPLAY "SAME" ELSE DISPLAY "CHANGED" END-IF
    SET LOCALE LC_ALL TO USER-DEFAULT
    CALL "NOLOCMAP" USING SAME-RESULT
    IF SAME-RESULT = "Y" DISPLAY "SAME" ELSE DISPLAY "CHANGED" END-IF
    SET LOCALE LC_CTYPE TO L1
    CALL "NOLOCMAP" USING SAME-RESULT
    IF SAME-RESULT = "Y" DISPLAY "SAME" ELSE DISPLAY "CHANGED" END-IF
    SET LOCALE LC_CTYPE TO L2
    CALL "NOLOCMAP" USING SAME-RESULT
    IF SAME-RESULT = "Y" DISPLAY "SAME" ELSE DISPLAY "CHANGED" END-IF
    STOP RUN.
END PROGRAM NOLOC.
IDENTIFICATION DIVISION.
PROGRAM-ID. NOLOCMAP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PASS-NO PIC 9 VALUE 0.
01 FIRST-UP PIC X(120).
01 FIRST-LO PIC X(120).
01 LETTERS PIC X(52) VALUE
   "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ".
LINKAGE SECTION.
01 R PIC X.
PROCEDURE DIVISION USING R.
M1.
    IF PASS-NO = 0
        MOVE FUNCTION UPPER-CASE (LETTERS) TO FIRST-UP
        MOVE FUNCTION LOWER-CASE (LETTERS) TO FIRST-LO
        MOVE 1 TO PASS-NO
    END-IF
    MOVE "N" TO R
    IF FUNCTION UPPER-CASE (LETTERS) = FIRST-UP
       AND FUNCTION LOWER-CASE (LETTERS) = FIRST-LO
        MOVE "Y" TO R
    END-IF
    EXIT PROGRAM.
END PROGRAM NOLOCMAP.
