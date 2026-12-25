      *>--- conformance-case
      *> id: strong14_locale_of_editing_and_de_editing
      *> rules: [GR-14.6.6-6, 2014-GR-14.6.6-6, 2002-GR-14.5.6-6]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.6.6 GR6: "For a data item described with a LOCALE
      *> phrase, if a locale-name is specified, locale category
      *> LC_MONETARY in that locale is used for editing and de-editing
      *> of the data item. If a locale-name is not specified, category
      *> LC_MONETARY in the locale current at the time of editing or
      *> de-editing is used." The two locales write 1,234.50 with
      *> different separators. A and B name their locales; C names
      *> none, and its group receives the text of B, so that C holds
      *> the text of the locale current when it is de-edited. The
      *> locale that is not the item's is current each time A and B are
      *> edited and de-edited: a compiler that takes the current locale
      *> for them, or for C the one of the program's start, gets
      *> another text or another number than 1234.50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LEDE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-MONETARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-G.
          05 A PIC ZZZ9.99 LOCALE IS L1 SIZE IS 20.
       01 B-G.
          05 B PIC ZZZ9.99 LOCALE IS L2 SIZE IS 20.
       01 C-G.
          05 C PIC ZZZ9.99 LOCALE SIZE IS 20.
       01 N PIC 9(6)V99.
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_MONETARY TO L2
           MOVE 1234.50 TO A
           MOVE 1234.50 TO C
           SET LOCALE LC_MONETARY TO L1
           MOVE 1234.50 TO B
           IF A-G NOT = B-G DISPLAY "A AND B DIFFER"
           ELSE DISPLAY "A AND B AGREE" END-IF
           IF C-G = B-G DISPLAY "C EDITED IN L2"
           ELSE DISPLAY "C WRONG IN L2" END-IF
           MOVE B TO N
           IF N = 1234.50 DISPLAY "B DE-EDITED IN L2"
           ELSE DISPLAY "B DE-EDITED WRONG" END-IF
           MOVE 1234.50 TO C
           IF C-G = A-G DISPLAY "C EDITED IN L1"
           ELSE DISPLAY "C WRONG IN L1" END-IF
           MOVE 0 TO N
           MOVE C TO N
           IF N = 1234.50 DISPLAY "C DE-EDITED IN L1"
           ELSE DISPLAY "C DE-EDITED WRONG IN L1" END-IF
           SET LOCALE LC_MONETARY TO L2
           MOVE 0 TO N
           MOVE A TO N
           IF N = 1234.50 DISPLAY "A DE-EDITED IN L1"
           ELSE DISPLAY "A DE-EDITED WRONG" END-IF
           MOVE B-G TO C-G
           MOVE 0 TO N
           MOVE C TO N
           IF N = 1234.50 DISPLAY "C DE-EDITED IN L2"
           ELSE DISPLAY "C DE-EDITED WRONG IN L2" END-IF
           STOP RUN.
