*>--- conformance-case
*> id: locale_picture_under_decimal_point_is_comma
*> rules: [GR-12.3.7.4-14, 2014-GR-12.3.6.3-14, 2002-GR-12.2.6.3-14]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:12.3.7.4 GR14 (§2014:12.3.6.3 GR14 and §2002:12.2.6.3 GR14 the same): "The DECIMAL-POINT IS COMMA clause has no effect
*> on the editing or de-editing of a data item described with the locale format of the PICTURE clause", and in its
*> character-string the decimal separator is always the period (the NOTE of b). S23LPNO has the clause and S23LPYE has not.
*> Both edit 12.34 to the same PICTURE Z9.99 LOCALE item, so the two results are the same characters, whatever the current
*> locale writes; and S23LPNO de-edits its item to 12.34. S23LPMN makes the current locale one that has a
*> decimal separator, which not every locale has. In S23LPNO the item N shows that the clause is in effect there.
*> Fails if the clause makes the period of the character-string a grouping separator, or changes the separator inserted.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23LPMN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LM IS SUITE-OTHER-LC-MONETARY.
PROCEDURE DIVISION.
MAIN-P.
    SET LOCALE LC_MONETARY TO LM
    CALL "S23LPNO"
    STOP RUN.
END PROGRAM S23LPMN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23LPNO.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V PIC 99V99 VALUE 12,34.
01 W PIC 99V99 VALUE 0.
01 N PIC 99,99.
01 A PIC Z9.99 LOCALE SIZE IS 12.
01 G PIC X(12) VALUE SPACES.
PROCEDURE DIVISION.
MAIN-P.
    MOVE V TO N
    DISPLAY N
    MOVE V TO A
    CALL "S23LPYE" USING G
    IF A = G AND A NOT = SPACES DISPLAY "THE SAME EDITED ITEM" ELSE DISPLAY "ANOTHER EDITED ITEM" END-IF
    MOVE A TO W
    IF W = 12,34 DISPLAY "THE SAME VALUE" ELSE DISPLAY "ANOTHER VALUE" END-IF
    GOBACK.
END PROGRAM S23LPNO.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23LPYE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V PIC 99V99 VALUE 12.34.
01 A PIC Z9.99 LOCALE SIZE IS 12.
LINKAGE SECTION.
01 G PIC X(12).
PROCEDURE DIVISION USING G.
MAIN-P.
    MOVE V TO A
    MOVE A TO G
    GOBACK.
END PROGRAM S23LPYE.
