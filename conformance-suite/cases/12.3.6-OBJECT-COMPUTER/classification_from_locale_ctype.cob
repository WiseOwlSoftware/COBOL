*>--- conformance-case
*> id: classification_from_locale_ctype
*> rules: [GR-12.3.6.4-5, GR-12.3.6.4-7, 2014-GR-12.3.5.3-5,
*>    2014-GR-12.3.5.3-7, 2002-GR-12.2.5.3-5, 2002-GR-12.2.5.3-7,
*>    2014-GR-8.8.4.1.3.3-3, GR-8.8.4.4.4-3, GR-12.3.6.4-6,
*>    2014-GR-12.3.5.3-6, 2002-GR-12.2.5.3-6, 2002-GR-8.8.4.1.3.3-2,
*>    2002-GR-8.2-T1.2, 2014-GR-8.2-T1.2, GR-8.2.1-T1.2, GR-14.6.6-2,
*>    2014-GR-14.6.6-2, 2002-GR-14.5.6-2]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2014:12.3.5.3 GR7: when the CHARACTER CLASSIFICATION clause is specified, LC_CTYPE of the locale is used for "the
*> classification of characters for class tests ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER". GR5 c and h: SYSTEM-DEFAULT
*> takes the classification of the system default locale, one that every implementor provides (§2014:8.2).
*> What a locale adds is its own, but what LC_CTYPE is comes from ISO/IEC 9945 clause 7 (§2014:8.2), for every locale: the
*> letters A to Z always belong to its uppercase class, a to z to its lowercase class, both to its alphabetic class, and a
*> character of the space class or a digit never belongs to an alphabetic class. That a letter of the uppercase class is not
*> in the lowercase class too it does not say, so ALPHABETIC-LOWER of "AXZ" and ALPHABETIC-UPPER of "axz" are not shown.
*> So with the locale, "A C" is not alphabetic: ALPHABETIC takes "characters identified as alphabetic in locale category
*> LC_CTYPE" (§2014:8.8.4.1.3.3 GR3b 1). Without one, space is among the characters that ALPHABETIC allows (GR3b 2). The
*> same is true of "A C" and ALPHABETIC-UPPER (d) and of "a c" and ALPHABETIC-LOWER (c). The second program, which has no clause, shows the same items the other way: the clause is what made the difference.
*> Each line shows ALPHABETIC, ALPHABETIC-UPPER and ALPHABETIC-LOWER as Y or N, a condition not shown as -, alphanumeric and
*> then national.
IDENTIFICATION DIVISION.
PROGRAM-ID. CTYPELOC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT SYSTEM-DEFAULT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T PIC X(3).
01 U PIC N(3) USAGE NATIONAL.
01 R PIC X(3).
01 S PIC X(3).
PROCEDURE DIVISION.
M1.
    DISPLAY "LOCALE"
    MOVE "AXZ" TO T MOVE N"AXZ" TO U
    PERFORM CLASSES
    MOVE "-" TO R (3:1) S (3:1)
    DISPLAY " AXZ " R " " S
    MOVE "axz" TO T MOVE N"axz" TO U
    PERFORM CLASSES
    MOVE "-" TO R (2:1) S (2:1)
    DISPLAY " axz " R " " S
    MOVE "A c" TO T MOVE N"A c" TO U
    PERFORM CLASSES
    DISPLAY " A c " R " " S
    MOVE "A C" TO T MOVE N"A C" TO U
    PERFORM CLASSES
    DISPLAY " A C " R " " S
    MOVE "A1C" TO T MOVE N"A1C" TO U
    PERFORM CLASSES
    DISPLAY " A1C " R " " S
    MOVE "a1c" TO T MOVE N"a1c" TO U
    PERFORM CLASSES
    DISPLAY " a1c " R " " S
    MOVE "a c" TO T MOVE N"a c" TO U
    PERFORM CLASSES
    DISPLAY " a c " R " " S
    CALL "CTYPENO"
    STOP RUN.
CLASSES.
    MOVE "NNN" TO R S
    IF T IS ALPHABETIC MOVE "Y" TO R (1:1) END-IF
    IF T IS ALPHABETIC-UPPER MOVE "Y" TO R (2:1) END-IF
    IF T IS ALPHABETIC-LOWER MOVE "Y" TO R (3:1) END-IF
    IF U IS ALPHABETIC MOVE "Y" TO S (1:1) END-IF
    IF U IS ALPHABETIC-UPPER MOVE "Y" TO S (2:1) END-IF
    IF U IS ALPHABETIC-LOWER MOVE "Y" TO S (3:1) END-IF.
END PROGRAM CTYPELOC.
IDENTIFICATION DIVISION.
PROGRAM-ID. CTYPENO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T PIC X(3).
01 U PIC N(3) USAGE NATIONAL.
01 R PIC X(3).
01 S PIC X(3).
PROCEDURE DIVISION.
M1.
    DISPLAY "NO LOCALE"
    MOVE "A c" TO T MOVE N"A c" TO U
    PERFORM CLASSES
    DISPLAY " A c " R " " S
    MOVE "A C" TO T MOVE N"A C" TO U
    PERFORM CLASSES
    DISPLAY " A C " R " " S
    MOVE "A1C" TO T MOVE N"A1C" TO U
    PERFORM CLASSES
    DISPLAY " A1C " R " " S
    MOVE "a1c" TO T MOVE N"a1c" TO U
    PERFORM CLASSES
    DISPLAY " a1c " R " " S
    MOVE "a c" TO T MOVE N"a c" TO U
    PERFORM CLASSES
    DISPLAY " a c " R " " S
    EXIT PROGRAM.
CLASSES.
    MOVE "NNN" TO R S
    IF T IS ALPHABETIC MOVE "Y" TO R (1:1) END-IF
    IF T IS ALPHABETIC-UPPER MOVE "Y" TO R (2:1) END-IF
    IF T IS ALPHABETIC-LOWER MOVE "Y" TO R (3:1) END-IF
    IF U IS ALPHABETIC MOVE "Y" TO S (1:1) END-IF
    IF U IS ALPHABETIC-UPPER MOVE "Y" TO S (2:1) END-IF
    IF U IS ALPHABETIC-LOWER MOVE "Y" TO S (3:1) END-IF.
END PROGRAM CTYPENO.
