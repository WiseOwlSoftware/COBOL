      *>--- conformance-case
      *> id: locale_picture_separators_are_the_locales
      *> rules: [2002-GR-13.16.38.4-12, 2014-GR-13.18.40.4-12,
      *>    2014-GR-13.18.40.4-11, 2002-GR-13.16.38.4-11,
      *>    GR-13.18.40.5-12, GR-13.18.40.5-11, GR-13.18.40.4-18,
      *>    2014-GR-13.18.40.3-17, 2002-GR-13.16.38.3-17]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> A and B moved to a numeric item: the locale of the item's own
      *> locale-name-1 is used in de-editing too (§2023:13.18.40.5 GR11).
      *> One locale for both would misread one of the two images.
      *> §2002:13.16.38.4 GR12 and §2014:13.18.40.4 GR12: "The decimal
      *> separator, the grouping separator, and the number of digits in
      *> a group are determined from the locale category LC_MONETARY."
      *> One amount is edited by one picture in two locales whose
      *> separators differ (the harness promises it). NUMVAL-C and
      *> TEST-NUMVAL-C with a locale read the text by the same category
      *> (§2002:15.55.2 AR6, §2014:15.63.2 AR6): each text is an amount
      *> of its own locale and gives the number back.
      *> Fails if the separators are those of the picture, or of one
      *> locale for both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSEP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-MONETARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC Z(6)9.99 LOCALE IS L1 SIZE IS 40.
       01 B PIC Z(6)9.99 LOCALE IS L2 SIZE IS 40.
       01 X PIC X(40).
       01 V PIC 9(7)V99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1234567.89 TO A B
           IF A = B DISPLAY "SAME SEPARATORS"
           ELSE DISPLAY "SEPARATORS DIFFER" END-IF
           MOVE A TO X
           IF FUNCTION TEST-NUMVAL-C (X LOCALE L1) = 0
               DISPLAY "A IS AN AMOUNT OF L1"
           ELSE DISPLAY "A IS NO AMOUNT OF L1" END-IF
           MOVE FUNCTION NUMVAL-C (X LOCALE L1) TO V
           IF V = 1234567.89 DISPLAY "A READ BACK"
           ELSE DISPLAY "A WRONG" END-IF
           MOVE B TO X
           IF FUNCTION TEST-NUMVAL-C (X LOCALE L2) = 0
               DISPLAY "B IS AN AMOUNT OF L2"
           ELSE DISPLAY "B IS NO AMOUNT OF L2" END-IF
           MOVE FUNCTION NUMVAL-C (X LOCALE L2) TO V
           IF V = 1234567.89 DISPLAY "B READ BACK"
           ELSE DISPLAY "B WRONG" END-IF
           MOVE 0 TO V
           MOVE A TO V
           IF V = 1234567.89 DISPLAY "A DE-EDITED"
           ELSE DISPLAY "A NOT DE-EDITED" END-IF
           MOVE 0 TO V
           MOVE B TO V
           IF V = 1234567.89 DISPLAY "B DE-EDITED"
           ELSE DISPLAY "B NOT DE-EDITED" END-IF
           STOP RUN.
