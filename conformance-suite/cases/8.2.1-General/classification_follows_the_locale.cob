*>--- conformance-case
*> id: classification_follows_the_locale
*> rules: [GR-8.2.1-T1.2, 2014-GR-8.2-T1.2, 2002-GR-8.2-T1.2]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:8.2.1 table: LC_CTYPE affects "Character classification
*> and case conversion"; the row is the same in §2014:8.2 and
*> §2002:8.2. With a locale in effect for character classification
*> the ALPHABETIC condition is true of the "characters identified as
*> alphabetic in locale category LC_CTYPE of the current locale"
*> (§2023:8.8.4.4.4 GR3b), and without one of the letters A to Z and a to z
*> and the space alone. The space is left out of the count, for a
*> locale need not have it as alphabetic; the letters are 52.
*> Two programs count the alphabetic characters but the space among all
*> that CHAR gives. CTYLOC has CHARACTER CLASSIFICATION IS LOCALE, CTYNONE has
*> no such clause. The locale has at least one more alphabetic
*> character (the promise of the adapter), so CTYLOC counts more. A
*> compiler whose class condition does not ask the locale counts
*> the same number twice.
IDENTIFICATION DIVISION.
PROGRAM-ID. CTYMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-WIDER-LC-CTYPE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WITH-LOCALE    PIC 9(7).
01  WITHOUT-LOCALE PIC 9(7).
PROCEDURE DIVISION.
MAIN-P.
    SET LOCALE LC_CTYPE TO L1
    CALL "CTYLOC" USING WITH-LOCALE
    CALL "CTYNONE" USING WITHOUT-LOCALE
    IF WITHOUT-LOCALE = 52 DISPLAY "BASIC LETTERS" ELSE DISPLAY "OTHER CHARACTERS TOO" END-IF
    IF WITH-LOCALE > WITHOUT-LOCALE DISPLAY "MORE BY THE LOCALE" ELSE DISPLAY "NO MORE BY THE LOCALE" END-IF
    STOP RUN.
END PROGRAM CTYMAIN.

IDENTIFICATION DIVISION.
PROGRAM-ID. CTYLOC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER CHARACTER CLASSIFICATION IS LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  LAST-ONE PIC 9(7).
01  I        PIC 9(7).
01  C        PIC X.
01  BLANK-ONE PIC X VALUE SPACE.
LINKAGE SECTION.
01  N        PIC 9(7).
PROCEDURE DIVISION USING N.
MAIN-P.
    MOVE 0 TO N
    COMPUTE LAST-ONE = FUNCTION ORD(HIGH-VALUE)
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > LAST-ONE
        MOVE FUNCTION CHAR(I) TO C
        IF C IS ALPHABETIC ADD 1 TO N END-IF
    END-PERFORM
    IF BLANK-ONE IS ALPHABETIC SUBTRACT 1 FROM N END-IF
    GOBACK.
END PROGRAM CTYLOC.

IDENTIFICATION DIVISION.
PROGRAM-ID. CTYNONE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  LAST-ONE PIC 9(7).
01  I        PIC 9(7).
01  C        PIC X.
01  BLANK-ONE PIC X VALUE SPACE.
LINKAGE SECTION.
01  N        PIC 9(7).
PROCEDURE DIVISION USING N.
MAIN-P.
    MOVE 0 TO N
    COMPUTE LAST-ONE = FUNCTION ORD(HIGH-VALUE)
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > LAST-ONE
        MOVE FUNCTION CHAR(I) TO C
        IF C IS ALPHABETIC ADD 1 TO N END-IF
    END-PERFORM
    IF BLANK-ONE IS ALPHABETIC SUBTRACT 1 FROM N END-IF
    GOBACK.
END PROGRAM CTYNONE.
