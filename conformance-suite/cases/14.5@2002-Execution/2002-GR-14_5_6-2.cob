*>--- conformance-case
*> id: 2002-GR-14_5_6-2
*> rules: [2002-GR-14.5.6-2, 2002-GR-8.2-T1.2, 2014-GR-14.6.6-2, GR-14.6.6-2, 2014-GR-8.2-T1.2, GR-8.2.1-T1.2]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2002:14.5.6 GR2: "On activation of a runtime element, if the CHARACTER CLASSIFICATION clause is specified in the
*> OBJECT-COMPUTER paragraph, category LC_CTYPE in the specified locale is used for character classification in the
*> class test and the UPPER-CASE and LOWER-CASE intrinsic functions." §2002:8.2 Table 1 row 2: "LC_CTYPE | Character
*> classification and case conversion". CHARACTER CLASSIFICATION IS LOCALE takes the category of the current locale,
*> here the user default one and then the system default one. Which characters a locale adds to its classes is not
*> portable. ISO/IEC 9945-2 puts the letters A to Z in class upper and a to z in class lower of every locale, and a
*> digit in neither. It leaves the counterpart of a letter to the locale, so the case functions are asked in a named
*> locale, which gives every basic letter but i and I its own counterpart (the harness promises it).
*> A compiler whose class tests or whose UPPER-CASE and LOWER-CASE functions find no class data in the locale, or take
*> them from another category, displays a line with WRONG.
*> The later texts have the same rule: §2014:14.6.6 GR2, §2023:14.6.6 GR2, §2014:8.2 Table 1 row 2, §2023:8.2.1 Table 1
*> row 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. CTYPEM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE.
PROCEDURE DIVISION.
MAIN-P.
    SET LOCALE LC_CTYPE TO USER-DEFAULT
    CALL "CTYPES"
    SET LOCALE LC_CTYPE TO SYSTEM-DEFAULT
    CALL "CTYPES"
    SET LOCALE LC_CTYPE TO L1
    CALL "CTYPES"
    CALL "CASES"
    STOP RUN.
END PROGRAM CTYPEM.
IDENTIFICATION DIVISION.
PROGRAM-ID. CTYPES.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER CHARACTER CLASSIFICATION IS LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 U PIC X(6) VALUE "ABCXYZ".
01 L PIC X(6) VALUE "abcxyz".
01 D PIC X(6) VALUE "ABC123".
PROCEDURE DIVISION.
MAIN-P.
    IF U IS ALPHABETIC AND U IS ALPHABETIC-UPPER AND U IS NOT ALPHABETIC-LOWER
        DISPLAY "UPPER OK"
    ELSE
        DISPLAY "UPPER WRONG"
    END-IF
    IF L IS ALPHABETIC AND L IS ALPHABETIC-LOWER AND L IS NOT ALPHABETIC-UPPER
        DISPLAY "LOWER OK"
    ELSE
        DISPLAY "LOWER WRONG"
    END-IF
    IF D IS ALPHABETIC
        DISPLAY "DIGITS WRONG"
    ELSE
        DISPLAY "DIGITS OK"
    END-IF
    GOBACK.
END PROGRAM CTYPES.
IDENTIFICATION DIVISION.
PROGRAM-ID. CASES.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER CHARACTER CLASSIFICATION IS LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 U PIC X(6) VALUE "ABCXYZ".
01 L PIC X(6) VALUE "abcxyz".
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION UPPER-CASE (L) = U AND FUNCTION LOWER-CASE (U) = L
        DISPLAY "CASE OK"
    ELSE
        DISPLAY "CASE WRONG"
    END-IF
    GOBACK.
END PROGRAM CASES.
