*>--- conformance-case
*> id: low_value_in_the_class_clause
*> rules: [GR-12.3.7.4-9, 2014-GR-12.3.6.3-9, 2002-GR-12.2.6.3-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.3.7.4 GR9 (§2014:12.3.6.3 GR9 and §2002:12.2.6.3 GR9 the same): LOW-VALUE is the character with
*> the lowest ordinal position in the program collating sequence, "except when this figurative constant is specified as a
*> literal in the SPECIAL-NAMES paragraph". There it is the lowest of the native sequence (GR10).
*> The program collating sequence AL of S23LVCLS has B first, so LOW-VALUE in its PROCEDURE DIVISION is B. The class LV
*> of the literal LOW-VALUE holds the native lowest character and not B. That character is the argument, the LOW-VALUE of
*> S23LVMAI, which has no PROGRAM COLLATING SEQUENCE clause.
*> Fails if the constant in the CLASS clause is that of the program collating sequence.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23LVMAI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE LOW-VALUE TO N.
    CALL "S23LVCLS" USING N.
    STOP RUN.
END PROGRAM S23LVMAI.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23LVCLS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE IS AL.
SPECIAL-NAMES.
    ALPHABET AL IS "B" "A"
    CLASS LV IS LOW-VALUE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X.
LINKAGE SECTION.
01 N PIC X.
PROCEDURE DIVISION USING N.
MAIN-P.
    MOVE LOW-VALUE TO X.
    DISPLAY "LOW-VALUE IS " X.
    IF X IS LV DISPLAY "B IS IN THE CLASS" ELSE DISPLAY "B IS NOT IN THE CLASS".
    IF N IS LV DISPLAY "THE NATIVE LOWEST IS IN THE CLASS" ELSE DISPLAY "THE NATIVE LOWEST IS NOT IN THE CLASS".
LAST-P.
    GOBACK.
END PROGRAM S23LVCLS.
