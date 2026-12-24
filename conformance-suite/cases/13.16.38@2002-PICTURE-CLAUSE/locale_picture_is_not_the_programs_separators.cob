      *>--- conformance-case
      *> id: locale_picture_is_not_the_programs_separators
      *> rules: [2002-GR-13.16.38.4-11, 2002-GR-13.16.38.4-12,
      *>    2002-GR-13.16.38.3-15, 2014-GR-13.18.40.3-15,
      *>    2014-GR-13.18.40.4-12]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.4 GR12: the decimal separator, the grouping
      *> separator and the number of digits in a group of a PICTURE
      *> with the LOCALE phrase come from the locale category
      *> LC_MONETARY. They do not come from the program: LOCPIC,
      *> and LOCCOM, whose SPECIAL-NAMES says DECIMAL-POINT IS
      *> COMMA, name no locale and so edit the same value
      *> 1234567.89 with the current locale (GR11), and give the
      *> same forty characters, whatever the locale is.
      *> NUMVAL-C with LOCALE reads the item by the same category
      *> (§2002:15.55.2 AR6): the value it gives is the integer
      *> 1234567.
      *> §2002:13.16.38.3 GR15: the item is numeric-edited:
      *> INITIALIZE REPLACING NUMERIC-EDITED DATA sets it to 42 and
      *> leaves it otherwise as a MOVE of 42 does.
      *> Fails if the separators are those of the picture or of the
      *> DECIMAL-POINT clause.
      *> The 2014 text has the same rules: §2014:13.18.40.4 GR11 and
      *> GR12, §2014:13.18.40.3 GR15 and §2014:15.63.2 AR6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC 9(7)V99 VALUE 1234567.89.
       01  L1 PIC Z(6)9.99 LOCALE SIZE IS 40.
       01  L2 PIC X(40).
       01  LI PIC Z(6)9 LOCALE SIZE IS 40.
       01  LJ PIC Z(6)9 LOCALE SIZE IS 40.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE V TO L1
           CALL "LOCCOM" USING V L2
           IF L1 = L2
               DISPLAY "SAME CHARACTERS"
           ELSE
               DISPLAY "WRONG: SAME CHARACTERS"
           END-IF
           MOVE 1234567 TO LI
           MOVE LI TO L2
           IF FUNCTION NUMVAL-C (L2 LOCALE) = 1234567
               DISPLAY "VALUE READ BACK"
           ELSE
               DISPLAY "WRONG: VALUE READ BACK"
           END-IF
           MOVE 42 TO LI
           INITIALIZE LJ REPLACING NUMERIC-EDITED DATA BY 42
           IF LI = LJ
               DISPLAY "NUMERIC-EDITED"
           ELSE
               DISPLAY "WRONG: NUMERIC-EDITED"
           END-IF
           STOP RUN.
       END PROGRAM LOCPIC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCCOM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC Z(6)9.99 LOCALE SIZE IS 40.
       LINKAGE SECTION.
       01  P PIC 9(7)V99.
       01  Q PIC X(40).
       PROCEDURE DIVISION USING P Q.
       SUB-PARA.
           MOVE P TO E
           MOVE E TO Q
           EXIT PROGRAM.
       END PROGRAM LOCCOM.
